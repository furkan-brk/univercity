package repository

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/content/internal/domain"
)

type CommentRepo struct {
	db *pgxpool.Pool
}

func NewCommentRepo(db *pgxpool.Pool) *CommentRepo { return &CommentRepo{db: db} }

func (r *CommentRepo) GetComments(ctx context.Context, postID, viewerID string, limit, offset int) ([]*domain.Comment, error) {
	rows, err := r.db.Query(ctx, `
		SELECT c.id, c.post_id, c.author_id,
			u.username, u.display_name, u.avatar_url,
			c.content, c.like_count, c.created_at
		FROM comments c
		JOIN users u ON u.id = c.author_id
		WHERE c.post_id = $1
		ORDER BY c.created_at ASC
		LIMIT $2 OFFSET $3
	`, postID, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var comments []*domain.Comment
	for rows.Next() {
		var c domain.Comment
		if err := rows.Scan(&c.ID, &c.PostID, &c.AuthorID, &c.AuthorUsername, &c.AuthorDisplayName, &c.AuthorAvatarURL, &c.Content, &c.LikeCount, &c.CreatedAt); err != nil {
			return nil, err
		}
		if viewerID != "" {
			r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM comment_likes WHERE comment_id=$1 AND user_id=$2)`, c.ID, viewerID).Scan(&c.IsLiked)
		}
		comments = append(comments, &c)
	}
	if comments == nil {
		comments = []*domain.Comment{}
	}
	return comments, nil
}

func (r *CommentRepo) CreateComment(ctx context.Context, postID, authorID, content string) (*domain.Comment, error) {
	var id string
	err := r.db.QueryRow(ctx, `
		INSERT INTO comments (post_id, author_id, content) VALUES ($1, $2, $3) RETURNING id
	`, postID, authorID, content).Scan(&id)
	if err != nil {
		return nil, err
	}
	r.db.Exec(ctx, `UPDATE posts SET comment_count = comment_count + 1 WHERE id = $1`, postID)

	var c domain.Comment
	err = r.db.QueryRow(ctx, `
		SELECT c.id, c.post_id, c.author_id,
			u.username, u.display_name, u.avatar_url,
			c.content, c.like_count, c.created_at
		FROM comments c
		JOIN users u ON u.id = c.author_id
		WHERE c.id = $1
	`, id).Scan(&c.ID, &c.PostID, &c.AuthorID, &c.AuthorUsername, &c.AuthorDisplayName, &c.AuthorAvatarURL, &c.Content, &c.LikeCount, &c.CreatedAt)
	return &c, err
}

func (r *CommentRepo) LikeComment(ctx context.Context, commentID, userID string) (liked bool, count int, err error) {
	_, insertErr := r.db.Exec(ctx, `INSERT INTO comment_likes (comment_id, user_id) VALUES ($1, $2)`, commentID, userID)
	if insertErr != nil {
		r.db.Exec(ctx, `DELETE FROM comment_likes WHERE comment_id=$1 AND user_id=$2`, commentID, userID)
		r.db.Exec(ctx, `UPDATE comments SET like_count = like_count - 1 WHERE id=$1 AND like_count > 0`, commentID)
		liked = false
	} else {
		r.db.Exec(ctx, `UPDATE comments SET like_count = like_count + 1 WHERE id=$1`, commentID)
		liked = true
	}
	r.db.QueryRow(ctx, `SELECT like_count FROM comments WHERE id=$1`, commentID).Scan(&count)
	return
}

func (r *CommentRepo) DeleteComment(ctx context.Context, commentID, authorID string) error {
	var postID string
	err := r.db.QueryRow(ctx, `DELETE FROM comments WHERE id=$1 AND author_id=$2 RETURNING post_id`, commentID, authorID).Scan(&postID)
	if err != nil {
		return err
	}
	r.db.Exec(ctx, `UPDATE posts SET comment_count = comment_count - 1 WHERE id=$1 AND comment_count > 0`, postID)
	return nil
}
