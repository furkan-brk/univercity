package repository

import (
	"context"
	"errors"
	"strconv"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/content/internal/domain"
)

type BlogRepo struct {
	db *pgxpool.Pool
}

func NewBlogRepo(db *pgxpool.Pool) *BlogRepo { return &BlogRepo{db: db} }

const blogSelectSQL = `
	SELECT
		b.id, b.author_id,
		b.author_username, b.author_display_name, b.author_avatar_url,
		b.title, b.content, b.summary, b.cover_image_url,
		b.category, b.tags, b.read_time_minutes,
		b.like_count, b.comment_count, b.save_count,
		b.is_published,
		b.university_id, b.university_name,
		b.created_at, b.updated_at
	FROM blogs b
`

func scanBlog(row pgx.Row) (*domain.Blog, error) {
	var b domain.Blog
	var tags []string
	err := row.Scan(
		&b.ID, &b.AuthorID,
		&b.AuthorUsername, &b.AuthorDisplayName, &b.AuthorAvatarURL,
		&b.Title, &b.Content, &b.Summary, &b.CoverImageURL,
		&b.Category, &tags, &b.ReadTimeMinutes,
		&b.LikeCount, &b.CommentCount, &b.SaveCount,
		&b.IsPublished,
		&b.UniversityID, &b.UniversityName,
		&b.CreatedAt, &b.UpdatedAt,
	)
	if err != nil {
		return nil, err
	}
	if tags != nil {
		b.Tags = tags
	} else {
		b.Tags = []string{}
	}
	return &b, nil
}

// CreateBlog resolves author/university info from the database and inserts a new blog.
func (r *BlogRepo) CreateBlog(ctx context.Context, authorID, username, universityID, title, content string, summary, coverImageURL *string, category string, tags []string, readTimeMinutes int) (*domain.Blog, error) {
	// Resolve author display_name and avatar from the users table
	displayName := username
	var avatarURL *string
	_ = r.db.QueryRow(ctx,
		`SELECT display_name, avatar_url FROM users WHERE id = $1`, authorID,
	).Scan(&displayName, &avatarURL)

	// Resolve university name if a university is linked
	var uniID *string
	var uniName *string
	if universityID != "" {
		uniID = &universityID
		var name string
		if err := r.db.QueryRow(ctx,
			`SELECT name FROM universities WHERE id = $1`, universityID,
		).Scan(&name); err == nil {
			uniName = &name
		}
	}

	var id string
	err := r.db.QueryRow(ctx, `
		INSERT INTO blogs (
			author_id, author_username, author_display_name, author_avatar_url,
			title, content, summary, cover_image_url,
			category, tags, read_time_minutes,
			university_id, university_name
		) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
		RETURNING id
	`,
		authorID, username, displayName, avatarURL,
		title, content, summary, coverImageURL,
		category, tags, readTimeMinutes,
		uniID, uniName,
	).Scan(&id)
	if err != nil {
		return nil, err
	}
	return r.GetBlogByID(ctx, id, authorID)
}

// GetBlogByID returns a single blog with like/save status for the requesting user.
func (r *BlogRepo) GetBlogByID(ctx context.Context, blogID, requestingUserID string) (*domain.Blog, error) {
	row := r.db.QueryRow(ctx, blogSelectSQL+`
		WHERE b.id = $1
	`, blogID)

	b, err := scanBlog(row)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}

	if requestingUserID != "" {
		r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM blog_likes WHERE blog_id=$1 AND user_id=$2)`, blogID, requestingUserID).Scan(&b.IsLiked)
		r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM blog_saves WHERE blog_id=$1 AND user_id=$2)`, blogID, requestingUserID).Scan(&b.IsSaved)
	}
	return b, nil
}

// ListBlogs returns paginated blogs with optional filters.
func (r *BlogRepo) ListBlogs(ctx context.Context, category, universityID, authorID string, limit, offset int, requestingUserID string) ([]*domain.Blog, error) {
	query := blogSelectSQL + ` WHERE b.is_published = true`
	args := []any{}
	argIdx := 1

	if category != "" {
		query += ` AND b.category = $` + strconv.Itoa(argIdx)
		args = append(args, category)
		argIdx++
	}
	if universityID != "" {
		query += ` AND b.university_id = $` + strconv.Itoa(argIdx)
		args = append(args, universityID)
		argIdx++
	}
	if authorID != "" {
		query += ` AND b.author_id = $` + strconv.Itoa(argIdx)
		args = append(args, authorID)
		argIdx++
	}

	query += ` ORDER BY b.created_at DESC LIMIT $` + strconv.Itoa(argIdx) + ` OFFSET $` + strconv.Itoa(argIdx+1)
	args = append(args, limit, offset)

	rows, err := r.db.Query(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return r.collectBlogs(ctx, rows, requestingUserID)
}

// UpdateBlog updates a blog's fields. Only the author can update.
func (r *BlogRepo) UpdateBlog(ctx context.Context, blogID, authorID, title, content string, summary *string, category string, tags []string, coverImageURL *string, readTimeMinutes int) (*domain.Blog, error) {
	tag, err := r.db.Exec(ctx, `
		UPDATE blogs
		SET title = $1, content = $2, summary = $3, category = $4, tags = $5,
		    cover_image_url = $6, read_time_minutes = $7, updated_at = NOW()
		WHERE id = $8 AND author_id = $9
	`, title, content, summary, category, tags, coverImageURL, readTimeMinutes, blogID, authorID)
	if err != nil {
		return nil, err
	}
	if tag.RowsAffected() == 0 {
		return nil, errors.New("blog not found or not the author")
	}
	return r.GetBlogByID(ctx, blogID, authorID)
}

// DeleteBlog deletes a blog. Only the author can delete.
func (r *BlogRepo) DeleteBlog(ctx context.Context, blogID, authorID string) error {
	tag, err := r.db.Exec(ctx, `DELETE FROM blogs WHERE id = $1 AND author_id = $2`, blogID, authorID)
	if err != nil {
		return err
	}
	if tag.RowsAffected() == 0 {
		return errors.New("blog not found or not the author")
	}
	return nil
}

// ToggleLike inserts or removes a like and updates the like_count.
func (r *BlogRepo) ToggleLike(ctx context.Context, blogID, userID string) (liked bool, count int, err error) {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return false, 0, err
	}
	defer tx.Rollback(ctx)

	_, insertErr := tx.Exec(ctx, `INSERT INTO blog_likes (blog_id, user_id) VALUES ($1, $2)`, blogID, userID)
	if insertErr != nil {
		// Already liked -> unlike
		if _, err := tx.Exec(ctx, `DELETE FROM blog_likes WHERE blog_id=$1 AND user_id=$2`, blogID, userID); err != nil {
			return false, 0, err
		}
		if _, err := tx.Exec(ctx, `UPDATE blogs SET like_count = like_count - 1 WHERE id=$1 AND like_count > 0`, blogID); err != nil {
			return false, 0, err
		}
		liked = false
	} else {
		if _, err := tx.Exec(ctx, `UPDATE blogs SET like_count = like_count + 1 WHERE id=$1`, blogID); err != nil {
			return false, 0, err
		}
		liked = true
	}

	if err := tx.QueryRow(ctx, `SELECT like_count FROM blogs WHERE id=$1`, blogID).Scan(&count); err != nil {
		return false, 0, err
	}
	return liked, count, tx.Commit(ctx)
}

// ToggleSave inserts or removes a save and updates the save_count.
func (r *BlogRepo) ToggleSave(ctx context.Context, blogID, userID string) (saved bool, count int, err error) {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return false, 0, err
	}
	defer tx.Rollback(ctx)

	_, insertErr := tx.Exec(ctx, `INSERT INTO blog_saves (blog_id, user_id) VALUES ($1, $2)`, blogID, userID)
	if insertErr != nil {
		// Already saved -> unsave
		if _, err := tx.Exec(ctx, `DELETE FROM blog_saves WHERE blog_id=$1 AND user_id=$2`, blogID, userID); err != nil {
			return false, 0, err
		}
		if _, err := tx.Exec(ctx, `UPDATE blogs SET save_count = save_count - 1 WHERE id=$1 AND save_count > 0`, blogID); err != nil {
			return false, 0, err
		}
		saved = false
	} else {
		if _, err := tx.Exec(ctx, `UPDATE blogs SET save_count = save_count + 1 WHERE id=$1`, blogID); err != nil {
			return false, 0, err
		}
		saved = true
	}

	if err := tx.QueryRow(ctx, `SELECT save_count FROM blogs WHERE id=$1`, blogID).Scan(&count); err != nil {
		return false, 0, err
	}
	return saved, count, tx.Commit(ctx)
}

// GetFeaturedBlogs returns the most popular blogs by like_count.
func (r *BlogRepo) GetFeaturedBlogs(ctx context.Context, limit int, requestingUserID string) ([]*domain.Blog, error) {
	rows, err := r.db.Query(ctx, blogSelectSQL+`
		WHERE b.is_published = true
		ORDER BY b.like_count DESC
		LIMIT $1
	`, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	return r.collectBlogs(ctx, rows, requestingUserID)
}

func (r *BlogRepo) collectBlogs(ctx context.Context, rows pgx.Rows, requestingUserID string) ([]*domain.Blog, error) {
	var blogs []*domain.Blog
	for rows.Next() {
		b, err := scanBlog(rows)
		if err != nil {
			return nil, err
		}
		blogs = append(blogs, b)
	}
	if blogs == nil {
		blogs = []*domain.Blog{}
	}

	// Batch check like/save status for viewer
	if requestingUserID != "" && len(blogs) > 0 {
		ids := make([]string, len(blogs))
		for i, b := range blogs {
			ids[i] = b.ID
		}

		// Batch like check
		likedRows, err := r.db.Query(ctx,
			`SELECT blog_id FROM blog_likes WHERE user_id = $1 AND blog_id = ANY($2)`,
			requestingUserID, ids)
		if err == nil {
			likedSet := make(map[string]bool)
			for likedRows.Next() {
				var bid string
				likedRows.Scan(&bid)
				likedSet[bid] = true
			}
			likedRows.Close()
			for _, b := range blogs {
				b.IsLiked = likedSet[b.ID]
			}
		}

		// Batch save check
		savedRows, err := r.db.Query(ctx,
			`SELECT blog_id FROM blog_saves WHERE user_id = $1 AND blog_id = ANY($2)`,
			requestingUserID, ids)
		if err == nil {
			savedSet := make(map[string]bool)
			for savedRows.Next() {
				var bid string
				savedRows.Scan(&bid)
				savedSet[bid] = true
			}
			savedRows.Close()
			for _, b := range blogs {
				b.IsSaved = savedSet[b.ID]
			}
		}
	}

	return blogs, nil
}

