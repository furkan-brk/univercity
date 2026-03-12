package repository

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/user/internal/domain"
)

type ActivityRepo struct {
	db *pgxpool.Pool
}

func NewActivityRepo(db *pgxpool.Pool) *ActivityRepo {
	return &ActivityRepo{db: db}
}

func (r *ActivityRepo) GetNotifications(ctx context.Context, userID, filterType string, limit, offset int) ([]*domain.Notification, error) {
	query := `
		SELECT n.id, n.user_id, n.type, n.actor_id,
			u.display_name, u.avatar_url,
			n.target_id, n.target_preview, n.is_read, n.created_at
		FROM notifications n
		JOIN users u ON u.id = n.actor_id
		WHERE n.user_id = $1
	`
	args := []any{userID}
	argIdx := 2

	if filterType != "" && filterType != "all" {
		query += fmt.Sprintf(` AND n.type = $%d`, argIdx)
		args = append(args, filterType)
		argIdx++
	}

	query += fmt.Sprintf(` ORDER BY n.created_at DESC LIMIT $%d OFFSET $%d`, argIdx, argIdx+1)
	args = append(args, limit, offset)

	rows, err := r.db.Query(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var notifications []*domain.Notification
	for rows.Next() {
		var n domain.Notification
		if err := rows.Scan(&n.ID, &n.UserID, &n.Type, &n.ActorID,
			&n.ActorName, &n.ActorAvatar,
			&n.TargetID, &n.TargetPreview, &n.IsRead, &n.CreatedAt); err != nil {
			return nil, err
		}
		notifications = append(notifications, &n)
	}
	if notifications == nil {
		notifications = []*domain.Notification{}
	}
	return notifications, nil
}

func (r *ActivityRepo) GetStats(ctx context.Context, userID string) (*domain.ActivityStats, error) {
	var stats domain.ActivityStats
	// New followers in last 7 days
	r.db.QueryRow(ctx, `
		SELECT COUNT(*) FROM follows
		WHERE followee_id = $1 AND created_at > NOW() - INTERVAL '7 days'
	`, userID).Scan(&stats.NewFollowers)

	// Users who unfollowed in last 7 days — for MVP, return 0 since we
	// don't track unfollow events yet.
	stats.Unfollowed = 0
	return &stats, nil
}

func (r *ActivityRepo) MarkAsRead(ctx context.Context, notificationID, userID string) error {
	_, err := r.db.Exec(ctx, `
		UPDATE notifications SET is_read = true
		WHERE id = $1 AND user_id = $2
	`, notificationID, userID)
	return err
}
