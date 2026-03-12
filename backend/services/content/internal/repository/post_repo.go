package repository

import (
	"context"
	"errors"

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
		p.created_at
	FROM posts p
	JOIN users u ON u.id = p.author_id
	LEFT JOIN universities univ ON univ.id = p.university_id
`

func scanPost(row pgx.Row, viewerID string) (*domain.Post, error) {
	var p domain.Post
	var mediaURLs, tags []string
	err := row.Scan(
		&p.ID, &p.AuthorID,
		&p.AuthorUsername, &p.AuthorDisplayName, &p.AuthorAvatarURL,
		&p.UniversityID, &p.UniversityName,
		&p.Type, &p.Content, &mediaURLs, &tags,
		&p.LikeCount, &p.CommentCount, &p.SaveCount,
		&p.Scope, &p.IsOrganicFeatured, &p.IsManualFeatured,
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
func (r *PostRepo) CreatePost(ctx context.Context, authorID, universityID, postType, content, scope string, tags []string) (*domain.Post, error) {
	var uniID *string
	if universityID != "" {
		uniID = &universityID
	}

	var id string
	err := r.db.QueryRow(ctx, `
		INSERT INTO posts (author_id, university_id, type, content, tags, scope)
		VALUES ($1, $2, $3, $4, $5, $6)
		RETURNING id
	`, authorID, uniID, postType, content, tags, scope).Scan(&id)
	if err != nil {
		return nil, err
	}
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
		// Check like/save for viewer in bulk would be better, for now per post
		if viewerID != "" && p.ID != "" {
			r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM post_likes WHERE post_id=$1 AND user_id=$2)`, p.ID, viewerID).Scan(&p.IsLiked)
		}
		posts = append(posts, p)
	}
	if posts == nil {
		posts = []*domain.Post{}
	}
	return posts, nil
}

// LikePost toggles like and returns the new like count.
func (r *PostRepo) LikePost(ctx context.Context, postID, userID string) (liked bool, count int, err error) {
	// Try insert
	_, insertErr := r.db.Exec(ctx, `
		INSERT INTO post_likes (post_id, user_id) VALUES ($1, $2)
	`, postID, userID)

	if insertErr != nil {
		// Already liked → unlike
		r.db.Exec(ctx, `DELETE FROM post_likes WHERE post_id=$1 AND user_id=$2`, postID, userID)
		r.db.Exec(ctx, `UPDATE posts SET like_count = like_count - 1 WHERE id=$1 AND like_count > 0`, postID)
		liked = false
	} else {
		r.db.Exec(ctx, `UPDATE posts SET like_count = like_count + 1 WHERE id=$1`, postID)
		liked = true
	}
	r.db.QueryRow(ctx, `SELECT like_count FROM posts WHERE id=$1`, postID).Scan(&count)
	return
}

// SavePost toggles save and returns new save count.
func (r *PostRepo) SavePost(ctx context.Context, postID, userID string) (saved bool, count int, err error) {
	_, insertErr := r.db.Exec(ctx, `
		INSERT INTO post_saves (post_id, user_id) VALUES ($1, $2)
	`, postID, userID)

	if insertErr != nil {
		r.db.Exec(ctx, `DELETE FROM post_saves WHERE post_id=$1 AND user_id=$2`, postID, userID)
		r.db.Exec(ctx, `UPDATE posts SET save_count = save_count - 1 WHERE id=$1 AND save_count > 0`, postID)
		saved = false
	} else {
		r.db.Exec(ctx, `UPDATE posts SET save_count = save_count + 1 WHERE id=$1`, postID)
		saved = true
	}
	r.db.QueryRow(ctx, `SELECT save_count FROM posts WHERE id=$1`, postID).Scan(&count)
	return
}
