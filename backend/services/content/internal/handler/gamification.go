package handler

import (
	"context"
	"log"

	"github.com/jackc/pgx/v5/pgxpool"
)

// addPoints awards gamification points to a user after a content action.
// It is best-effort and non-blocking: errors are logged but never propagated
// back to the caller so that the main request is not affected.
//
// The function:
//  1. Upserts user_points with the given delta
//  2. Updates the user's daily streak
//  3. Awards any badges the user now qualifies for
func addPoints(db *pgxpool.Pool, userID string, delta int) {
	go func() {
		ctx := context.Background()

		// 1. Upsert points
		if _, err := db.Exec(ctx, `
			INSERT INTO user_points (user_id, total_points)
			VALUES ($1, $2)
			ON CONFLICT (user_id) DO UPDATE
			SET total_points = user_points.total_points + $2,
			    updated_at = NOW()
		`, userID, delta); err != nil {
			log.Printf("WARNING: addPoints upsert failed for user %s: %v", userID, err)
			return
		}

		// 2. Update streak (same-day idempotent)
		updateStreak(ctx, db, userID)

		// 3. Check and award badges
		checkAndAwardBadges(ctx, db, userID)
	}()
}

// updateStreak maintains the user's consecutive-day activity streak.
func updateStreak(ctx context.Context, db *pgxpool.Pool, userID string) {
	// Use a single atomic UPDATE that handles all three cases:
	// - First activity ever (last_active_date IS NULL): set streak to 1
	// - Same day: no change
	// - Consecutive day (yesterday): increment streak
	// - Gap > 1 day: reset streak to 1
	if _, err := db.Exec(ctx, `
		UPDATE user_points SET
			streak_days = CASE
				WHEN last_active_date IS NULL THEN 1
				WHEN last_active_date = CURRENT_DATE THEN streak_days
				WHEN last_active_date = CURRENT_DATE - 1 THEN streak_days + 1
				ELSE 1
			END,
			last_active_date = CURRENT_DATE
		WHERE user_id = $1
	`, userID); err != nil {
		log.Printf("WARNING: updateStreak failed for user %s: %v", userID, err)
	}
}

// checkAndAwardBadges awards any badges the user qualifies for but hasn't earned yet.
// Currently checks required_points threshold against total_points.
func checkAndAwardBadges(ctx context.Context, db *pgxpool.Pool, userID string) {
	var totalPoints int
	if err := db.QueryRow(ctx,
		`SELECT total_points FROM user_points WHERE user_id = $1`, userID,
	).Scan(&totalPoints); err != nil {
		log.Printf("WARNING: badge check query failed for user %s: %v", userID, err)
		return
	}

	// Award badges whose required_points threshold the user has reached
	if _, err := db.Exec(ctx, `
		INSERT INTO user_badges (user_id, badge_id)
		SELECT $1, b.id FROM badges b
		WHERE b.required_points <= $2
		AND NOT EXISTS (
			SELECT 1 FROM user_badges ub
			WHERE ub.user_id = $1 AND ub.badge_id = b.id
		)
	`, userID, totalPoints); err != nil {
		log.Printf("WARNING: badge award failed for user %s: %v", userID, err)
	}
}
