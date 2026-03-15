package repository

import (
	"context"
	"log"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/user/internal/domain"
)

type GamificationRepo struct {
	db *pgxpool.Pool
}

func NewGamificationRepo(db *pgxpool.Pool) *GamificationRepo {
	return &GamificationRepo{db: db}
}

func (r *GamificationRepo) GetPoints(ctx context.Context, userID string) (*domain.UserPoints, error) {
	// Ensure row exists
	r.db.Exec(ctx, `
		INSERT INTO user_points (user_id, total_points) VALUES ($1, 0)
		ON CONFLICT (user_id) DO NOTHING
	`, userID)

	var up domain.UserPoints
	err := r.db.QueryRow(ctx, `
		SELECT up.user_id, u.username, u.display_name, u.avatar_url,
			up.total_points, up.streak_days, up.last_active_date, up.updated_at
		FROM user_points up
		JOIN users u ON u.id = up.user_id
		WHERE up.user_id = $1
	`, userID).Scan(
		&up.UserID, &up.Username, &up.DisplayName, &up.AvatarURL,
		&up.TotalPoints, &up.StreakDays, &up.LastActiveDate, &up.UpdatedAt,
	)
	if err != nil {
		return nil, err
	}
	up.Level, up.LevelName = domain.LevelFromPoints(up.TotalPoints)
	return &up, nil
}

func (r *GamificationRepo) GetLeaderboard(ctx context.Context, universityID string, limit int) ([]*domain.LeaderboardEntry, error) {
	rows, err := r.db.Query(ctx, `
		SELECT u.id, u.username, u.display_name, u.avatar_url, up.total_points
		FROM user_points up
		JOIN users u ON u.id = up.user_id
		WHERE ($1 = '' OR u.university_id = $2)
		ORDER BY up.total_points DESC
		LIMIT $3
	`, universityID, universityID, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var entries []*domain.LeaderboardEntry
	rank := 1
	for rows.Next() {
		var e domain.LeaderboardEntry
		if err := rows.Scan(&e.UserID, &e.Username, &e.DisplayName, &e.AvatarURL, &e.TotalPoints); err != nil {
			return nil, err
		}
		e.Rank = rank
		e.Level, _ = domain.LevelFromPoints(e.TotalPoints)
		entries = append(entries, &e)
		rank++
	}
	if entries == nil {
		entries = []*domain.LeaderboardEntry{}
	}
	return entries, nil
}

func (r *GamificationRepo) GetMyRank(ctx context.Context, userID, universityID string) (*domain.LeaderboardEntry, error) {
	var e domain.LeaderboardEntry
	err := r.db.QueryRow(ctx, `
		SELECT rank, user_id, username, display_name, avatar_url, total_points FROM (
			SELECT u.id as user_id, u.username, u.display_name, u.avatar_url,
				up.total_points,
				RANK() OVER (ORDER BY up.total_points DESC) as rank
			FROM user_points up
			JOIN users u ON u.id = up.user_id
			WHERE ($1 = '' OR u.university_id = $2)
		) ranked WHERE user_id = $3
	`, universityID, universityID, userID).Scan(
		&e.Rank, &e.UserID, &e.Username, &e.DisplayName, &e.AvatarURL, &e.TotalPoints,
	)
	if err != nil {
		return nil, err
	}
	e.Level, _ = domain.LevelFromPoints(e.TotalPoints)
	return &e, nil
}

func (r *GamificationRepo) GetMyBadges(ctx context.Context, userID string) ([]*domain.Badge, error) {
	rows, err := r.db.Query(ctx, `
		SELECT b.id, b.name, b.description, b.icon_url, b.category, b.required_points,
			CASE WHEN ub.user_id IS NOT NULL THEN true ELSE false END as is_earned,
			ub.earned_at
		FROM badges b
		LEFT JOIN user_badges ub ON ub.badge_id = b.id AND ub.user_id = $1
		ORDER BY b.required_points ASC
	`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var badges []*domain.Badge
	for rows.Next() {
		var b domain.Badge
		if err := rows.Scan(&b.ID, &b.Name, &b.Description, &b.IconURL, &b.Category, &b.RequiredPoints, &b.IsEarned, &b.EarnedAt); err != nil {
			return nil, err
		}
		badges = append(badges, &b)
	}
	if badges == nil {
		badges = []*domain.Badge{}
	}

	// Populate CurrentProgress for unearned badges based on user's total points.
	// Earned badges automatically get their required_points as progress.
	var totalPoints int
	if err := r.db.QueryRow(ctx,
		`SELECT COALESCE(total_points, 0) FROM user_points WHERE user_id = $1`, userID,
	).Scan(&totalPoints); err != nil {
		// If user has no points row yet, default to 0
		totalPoints = 0
	}
	for _, b := range badges {
		if b.IsEarned {
			b.CurrentProgress = b.RequiredPoints
		} else {
			// Cap progress at required_points
			if totalPoints >= b.RequiredPoints {
				b.CurrentProgress = b.RequiredPoints
			} else {
				b.CurrentProgress = totalPoints
			}
		}
	}

	return badges, nil
}

func (r *GamificationRepo) AddPoints(ctx context.Context, userID string, delta int, reason string) error {
	// Upsert points
	if _, err := r.db.Exec(ctx, `
		INSERT INTO user_points (user_id, total_points) VALUES ($1, $2)
		ON CONFLICT (user_id) DO UPDATE SET total_points = user_points.total_points + $2, updated_at = NOW()
	`, userID, delta); err != nil {
		return err
	}

	// Update streak
	r.updateStreak(ctx, userID)

	return r.checkAndAwardBadges(ctx, userID)
}

func (r *GamificationRepo) updateStreak(ctx context.Context, userID string) {
	var lastActive *time.Time
	var streakDays int
	if err := r.db.QueryRow(ctx, `SELECT last_active_date, streak_days FROM user_points WHERE user_id=$1`, userID).Scan(&lastActive, &streakDays); err != nil {
		log.Printf("WARNING: streak query failed: %v", err)
		return
	}

	today := time.Now().Truncate(24 * time.Hour)

	if lastActive == nil {
		// First activity ever
		if _, err := r.db.Exec(ctx, `UPDATE user_points SET streak_days = 1, last_active_date = $1 WHERE user_id = $2`, today, userID); err != nil {
			log.Printf("WARNING: streak init failed: %v", err)
		}
		return
	}

	lastDay := lastActive.Truncate(24 * time.Hour)
	diff := today.Sub(lastDay).Hours() / 24

	if diff < 1 {
		// Same day — no change
		return
	} else if diff < 2 {
		// Consecutive day — increment streak
		if _, err := r.db.Exec(ctx, `UPDATE user_points SET streak_days = streak_days + 1, last_active_date = $1 WHERE user_id = $2`, today, userID); err != nil {
			log.Printf("WARNING: streak increment failed: %v", err)
		}
	} else {
		// Streak broken — reset to 1
		if _, err := r.db.Exec(ctx, `UPDATE user_points SET streak_days = 1, last_active_date = $1 WHERE user_id = $2`, today, userID); err != nil {
			log.Printf("WARNING: streak reset failed: %v", err)
		}
	}
}

func (r *GamificationRepo) checkAndAwardBadges(ctx context.Context, userID string) error {
	var totalPoints int
	if err := r.db.QueryRow(ctx, `SELECT total_points FROM user_points WHERE user_id=$1`, userID).Scan(&totalPoints); err != nil {
		log.Printf("WARNING: badge check query failed: %v", err)
		return nil
	}
	// Award any badges user qualifies for but doesn't have yet
	if _, err := r.db.Exec(ctx, `
		INSERT INTO user_badges (user_id, badge_id)
		SELECT $1, b.id FROM badges b
		WHERE b.required_points <= $2
		AND NOT EXISTS (SELECT 1 FROM user_badges ub WHERE ub.user_id=$1 AND ub.badge_id=b.id)
	`, userID, totalPoints); err != nil {
		log.Printf("WARNING: badge award failed: %v", err)
	}
	return nil
}
