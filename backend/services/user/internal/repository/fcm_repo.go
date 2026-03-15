package repository

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
)

type FCMRepo struct {
	db *pgxpool.Pool
}

func NewFCMRepo(db *pgxpool.Pool) *FCMRepo {
	return &FCMRepo{db: db}
}

// UpsertToken inserts or updates an FCM token for the given user.
// If the token already exists (for any user), it updates the user_id and device_type.
func (r *FCMRepo) UpsertToken(ctx context.Context, userID, token, deviceType string) error {
	_, err := r.db.Exec(ctx, `
		INSERT INTO fcm_tokens (user_id, token, device_type)
		VALUES ($1, $2, $3)
		ON CONFLICT (token) DO UPDATE
			SET user_id = EXCLUDED.user_id,
			    device_type = EXCLUDED.device_type
	`, userID, token, deviceType)
	return err
}

// DeleteByUser removes all FCM tokens for the given user (e.g. on logout).
func (r *FCMRepo) DeleteByUser(ctx context.Context, userID string) error {
	_, err := r.db.Exec(ctx, `DELETE FROM fcm_tokens WHERE user_id = $1`, userID)
	return err
}

// GetTokensByUser returns all FCM tokens for a given user.
func (r *FCMRepo) GetTokensByUser(ctx context.Context, userID string) ([]string, error) {
	rows, err := r.db.Query(ctx, `SELECT token FROM fcm_tokens WHERE user_id = $1`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var tokens []string
	for rows.Next() {
		var t string
		if err := rows.Scan(&t); err != nil {
			return nil, err
		}
		tokens = append(tokens, t)
	}
	return tokens, rows.Err()
}
