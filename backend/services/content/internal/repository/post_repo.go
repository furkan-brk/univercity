package repository

import (
	"context"
	"errors"
	"log"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/content/internal/domain"
)

type PostRepo struct {
	db *pgxpool.Pool
}

func NewPostRepo(db *pgxpool.Pool) *PostRepo { return &PostRepo{db: db} }

const postSelectSQL = `
	SELECT
		p.id, p.author_id,
		u.username, u.display_name, u.avatar_url,
		p.university_id, univ.name,
		p.type, p.content, p.media_urls, p.tags,
		p.like_count, p.comment_count, p.save_count,
		p.scope, p.is_organic_featured, p.is_manual_featured,
		p.latitude, p.longitude, p.location_name,
		p.created_at
	FROM posts p
	JOIN users u ON u.id = p.author_id
	LEFT JOIN universities univ ON univ.id = p.university_id
`

func scanPost(row pgx.Row, _ string) (*domain.Post, error) {
	var p domain.Post
	var mediaURLs, tags []string
	err := row.Scan(
		&p.ID, &p.AuthorID,
		&p.AuthorUsername, &p.AuthorDisplayName, &p.AuthorAvatarURL,
		&p.UniversityID, &p.UniversityName,
		&p.Type, &p.Content, &mediaURLs, &tags,
		&p.LikeCount, &p.CommentCount, &p.SaveCount,
		&p.Scope, &p.IsOrganicFeatured, &p.IsManualFeatured,
		&p.Latitude, &p.Longitude, &p.LocationName,
		&p.CreatedAt,
	)
	if err != nil {
		return nil, err
	}
	if mediaURLs != nil {
		p.MediaURLs = mediaURLs
	} else {
		p.MediaURLs = []string{}
	}
	if tags != nil {
		p.Tags = tags
	} else {
		p.Tags = []string{}
	}
	return &p, nil
}

// CreatePost inserts a new post and returns its ID.
func (r *PostRepo) CreatePost(ctx context.Context, authorID, universityID, postType, content, scope string, tags []string, imageURL string, latitude, longitude *float64, locationName string) (*domain.Post, error) {
	var uniID *string
	if universityID != "" {
		uniID = &universityID
	}
	var imgURL *string
	if imageURL != "" {
		imgURL = &imageURL
	}
	var locName *string
	if locationName != "" {
		locName = &locationName
	}

	var id string
	err := r.db.QueryRow(ctx, `
		INSERT INTO posts (author_id, university_id, type, content, tags, scope, latitude, longitude, location_name)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
		RETURNING id
	`, authorID, uniID, postType, content, tags, scope, latitude, longitude, locName).Scan(&id)
	if err != nil {
		return nil, err
	}
	_ = imgURL // image_url handled via media_urls for now
	return r.GetByID(ctx, id, authorID)
}

// GetByID returns a single post with like/save status for the viewer.
func (r *PostRepo) GetByID(ctx context.Context, postID, viewerID string) (*domain.Post, error) {
	row := r.db.QueryRow(ctx, postSelectSQL+`
		WHERE p.id = $1
	`, postID)

	p, err := scanPost(row, viewerID)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	p.ID = postID

	// Check like/save status for viewer
	if viewerID != "" {
		r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM post_likes WHERE post_id=$1 AND user_id=$2)`, postID, viewerID).Scan(&p.IsLiked)
		r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM post_saves WHERE post_id=$1 AND user_id=$2)`, postID, viewerID).Scan(&p.IsSaved)
	}
	return p, nil
}

// GetFeedInUniversity returns paginated feed for a university.
func (r *PostRepo) GetFeedInUniversity(ctx context.Context, universityID, viewerID string, limit, offset int) ([]*domain.Post, error) {
	rows, err := r.db.Query(ctx, postSelectSQL+`
		WHERE p.university_id = $1
		ORDER BY p.created_at DESC
		LIMIT $2 OFFSET $3
	`, universityID, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return r.collectPosts(ctx, rows, viewerID)
}

// GetFeedBetween returns paginated cross-university feed.
func (r *PostRepo) GetFeedBetween(ctx context.Context, viewerID string, limit, offset int) ([]*domain.Post, error) {
	rows, err := r.db.Query(ctx, postSelectSQL+`
		WHERE p.scope = 'between'
		ORDER BY p.created_at DESC
		LIMIT $1 OFFSET $2
	`, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return r.collectPosts(ctx, rows, viewerID)
}

// GetUserPosts returns all posts by a specific user.
func (r *PostRepo) GetUserPosts(ctx context.Context, authorID, viewerID string, limit, offset int) ([]*domain.Post, error) {
	rows, err := r.db.Query(ctx, postSelectSQL+`
		WHERE p.author_id = $1
		ORDER BY p.created_at DESC
		LIMIT $2 OFFSET $3
	`, authorID, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return r.collectPosts(ctx, rows, viewerID)
}

func (r *PostRepo) collectPosts(ctx context.Context, rows pgx.Rows, viewerID string) ([]*domain.Post, error) {
	var posts []*domain.Post
	for rows.Next() {
		p, err := scanPost(rows, viewerID)
		if err != nil {
			return nil, err
		}
		posts = append(posts, p)
	}
	if posts == nil {
		posts = []*domain.Post{}
	}

	// Batch check like status for viewer (instead of N+1 individual queries)
	if viewerID != "" && len(posts) > 0 {
		ids := make([]string, len(posts))
		for i, p := range posts {
			ids[i] = p.ID
		}

		// Batch like check
		likedRows, err := r.db.Query(ctx,
			`SELECT post_id FROM post_likes WHERE user_id = $1 AND post_id = ANY($2)`,
			viewerID, ids)
		if err == nil {
			likedSet := make(map[string]bool)
			for likedRows.Next() {
				var pid string
				likedRows.Scan(&pid)
				likedSet[pid] = true
			}
			likedRows.Close()
			for _, p := range posts {
				p.IsLiked = likedSet[p.ID]
			}
		}

		// Batch save check
		savedRows, err := r.db.Query(ctx,
			`SELECT post_id FROM post_saves WHERE user_id = $1 AND post_id = ANY($2)`,
			viewerID, ids)
		if err == nil {
			savedSet := make(map[string]bool)
			for savedRows.Next() {
				var pid string
				savedRows.Scan(&pid)
				savedSet[pid] = true
			}
			savedRows.Close()
			for _, p := range posts {
				p.IsSaved = savedSet[p.ID]
			}
		}
	}

	return posts, nil
}

// GetTrendingPosts returns posts ordered by engagement score from the last 7 days.
func (r *PostRepo) GetTrendingPosts(ctx context.Context, viewerID string, limit, offset int) ([]*domain.Post, error) {
	rows, err := r.db.Query(ctx, postSelectSQL+`
		WHERE p.created_at > NOW() - INTERVAL '7 days'
		ORDER BY (p.like_count + p.comment_count * 2 + p.save_count * 3) DESC
		LIMIT $1 OFFSET $2
	`, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return r.collectPosts(ctx, rows, viewerID)
}

// SearchPosts searches posts by content text or tags.
func (r *PostRepo) SearchPosts(ctx context.Context, query, viewerID string, limit, offset int) ([]*domain.Post, error) {
	rows, err := r.db.Query(ctx, postSelectSQL+`
		WHERE p.content ILIKE $1 OR $2 = ANY(p.tags)
		ORDER BY p.created_at DESC
		LIMIT $3 OFFSET $4
	`, "%"+query+"%", query, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return r.collectPosts(ctx, rows, viewerID)
}

// GetTrendingTags returns the most used tags across all posts.
func (r *PostRepo) GetTrendingTags(ctx context.Context, limit int) ([]map[string]any, error) {
	rows, err := r.db.Query(ctx, `
		SELECT unnest(tags) AS tag, COUNT(*) AS post_count
		FROM posts
		WHERE array_length(tags, 1) > 0
		GROUP BY tag
		ORDER BY post_count DESC
		LIMIT $1
	`, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var tags []map[string]any
	for rows.Next() {
		var name string
		var count int
		if err := rows.Scan(&name, &count); err != nil {
			return nil, err
		}
		tags = append(tags, map[string]any{"name": name, "post_count": count})
	}
	if tags == nil {
		tags = []map[string]any{}
	}
	return tags, nil
}

// LikePost toggles like and returns the new like count.
func (r *PostRepo) LikePost(ctx context.Context, postID, userID string) (liked bool, count int, err error) {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return false, 0, err
	}
	defer tx.Rollback(ctx)

	// Try insert
	_, insertErr := tx.Exec(ctx, `INSERT INTO post_likes (post_id, user_id) VALUES ($1, $2)`, postID, userID)

	if insertErr != nil {
		// Already liked → unlike
		if _, err := tx.Exec(ctx, `DELETE FROM post_likes WHERE post_id=$1 AND user_id=$2`, postID, userID); err != nil {
			return false, 0, err
		}
		if _, err := tx.Exec(ctx, `UPDATE posts SET like_count = like_count - 1 WHERE id=$1 AND like_count > 0`, postID); err != nil {
			return false, 0, err
		}
		liked = false
	} else {
		if _, err := tx.Exec(ctx, `UPDATE posts SET like_count = like_count + 1 WHERE id=$1`, postID); err != nil {
			return false, 0, err
		}
		liked = true
	}

	if err := tx.QueryRow(ctx, `SELECT like_count FROM posts WHERE id=$1`, postID).Scan(&count); err != nil {
		return false, 0, err
	}

	if err := tx.Commit(ctx); err != nil {
		return false, 0, err
	}

	// Notification INSERT outside transaction (non-critical, best-effort)
	if liked {
		var authorID string
		if err := r.db.QueryRow(ctx, `SELECT author_id FROM posts WHERE id=$1`, postID).Scan(&authorID); err == nil {
			if authorID != userID {
				var content string
				r.db.QueryRow(ctx, `SELECT COALESCE(LEFT(content, 50), '') FROM posts WHERE id=$1`, postID).Scan(&content)
				if _, err := r.db.Exec(ctx, `INSERT INTO notifications (user_id, type, actor_id, target_id, target_preview) VALUES ($1, 'like', $2, $3, $4)`, authorID, userID, postID, content); err != nil {
					log.Printf("WARNING: notification insert failed: %v", err)
				}
			}
		}
	}

	return
}

// SavePost toggles save and returns new save count.
func (r *PostRepo) SavePost(ctx context.Context, postID, userID string) (saved bool, count int, err error) {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return false, 0, err
	}
	defer tx.Rollback(ctx)

	_, insertErr := tx.Exec(ctx, `INSERT INTO post_saves (post_id, user_id) VALUES ($1, $2)`, postID, userID)
	if insertErr != nil {
		if _, err := tx.Exec(ctx, `DELETE FROM post_saves WHERE post_id=$1 AND user_id=$2`, postID, userID); err != nil {
			return false, 0, err
		}
		if _, err := tx.Exec(ctx, `UPDATE posts SET save_count = save_count - 1 WHERE id=$1 AND save_count > 0`, postID); err != nil {
			return false, 0, err
		}
		saved = false
	} else {
		if _, err := tx.Exec(ctx, `UPDATE posts SET save_count = save_count + 1 WHERE id=$1`, postID); err != nil {
			return false, 0, err
		}
		saved = true
	}

	if err := tx.QueryRow(ctx, `SELECT save_count FROM posts WHERE id=$1`, postID).Scan(&count); err != nil {
		return false, 0, err
	}
	return saved, count, tx.Commit(ctx)
}
