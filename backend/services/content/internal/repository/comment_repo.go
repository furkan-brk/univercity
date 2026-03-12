package repository

import (
	"context"
	"log"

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
		comments = append(comments, &c)
	}
	if comments == nil {
		comments = []*domain.Comment{}
	}

	// Batch check like status for viewer (instead of N+1 individual queries)
	if viewerID != "" && len(comments) > 0 {
		ids := make([]string, len(comments))
		for i, c := range comments {
			ids[i] = c.ID
		}

		likedRows, err := r.db.Query(ctx,
			`SELECT comment_id FROM comment_likes WHERE user_id = $1 AND comment_id = ANY($2)`,
			viewerID, ids)
		if err == nil {
			likedSet := make(map[string]bool)
			for likedRows.Next() {
				var cid string
				likedRows.Scan(&cid)
				likedSet[cid] = true
			}
			likedRows.Close()
			for _, c := range comments {
				c.IsLiked = likedSet[c.ID]
			}
		}
	}

	return comments, nil
}

func (r *CommentRepo) CreateComment(ctx context.Context, postID, authorID, content string) (*domain.Comment, error) {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	var id string
	err = tx.QueryRow(ctx, `INSERT INTO comments (post_id, author_id, content) VALUES ($1, $2, $3) RETURNING id`, postID, authorID, content).Scan(&id)
	if err != nil {
		return nil, err
	}
	if _, err := tx.Exec(ctx, `UPDATE posts SET comment_count = comment_count + 1 WHERE id = $1`, postID); err != nil {
		return nil, err
	}
	if err := tx.Commit(ctx); err != nil {
		return nil, err
	}

	// Best-effort notification (outside transaction)
	var postAuthorID string
	if err := r.db.QueryRow(ctx, `SELECT author_id FROM posts WHERE id=$1`, postID).Scan(&postAuthorID); err == nil {
		if postAuthorID != authorID {
			preview := content
			if len(preview) > 50 {
				preview = preview[:50]
			}
			if _, err := r.db.Exec(ctx, `INSERT INTO notifications (user_id, type, actor_id, target_id, target_preview) VALUES ($1, 'comment', $2, $3, $4)`, postAuthorID, authorID, postID, preview); err != nil {
				log.Printf("WARNING: notification insert failed: %v", err)
			}
		}
	}

	// Fetch the created comment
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
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return false, 0, err
	}
	defer tx.Rollback(ctx)

	_, insertErr := tx.Exec(ctx, `INSERT INTO comment_likes (comment_id, user_id) VALUES ($1, $2)`, commentID, userID)
	if insertErr != nil {
		if _, err := tx.Exec(ctx, `DELETE FROM comment_likes WHERE comment_id=$1 AND user_id=$2`, commentID, userID); err != nil {
			return false, 0, err
		}
		if _, err := tx.Exec(ctx, `UPDATE comments SET like_count = like_count - 1 WHERE id=$1 AND like_count > 0`, commentID); err != nil {
			return false, 0, err
		}
		liked = false
	} else {
		if _, err := tx.Exec(ctx, `UPDATE comments SET like_count = like_count + 1 WHERE id=$1`, commentID); err != nil {
			return false, 0, err
		}
		liked = true
	}

	if err := tx.QueryRow(ctx, `SELECT like_count FROM comments WHERE id=$1`, commentID).Scan(&count); err != nil {
		return false, 0, err
	}
	return liked, count, tx.Commit(ctx)
}

func (r *CommentRepo) DeleteComment(ctx context.Context, commentID, authorID string) error {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	var postID string
	err = tx.QueryRow(ctx, `DELETE FROM comments WHERE id=$1 AND author_id=$2 RETURNING post_id`, commentID, authorID).Scan(&postID)
	if err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `UPDATE posts SET comment_count = comment_count - 1 WHERE id=$1 AND comment_count > 0`, postID); err != nil {
		return err
	}
	return tx.Commit(ctx)
}
