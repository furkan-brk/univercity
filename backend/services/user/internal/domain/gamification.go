package domain

import "time"

type UserPoints struct {
	UserID         string     `json:"user_id"`
	Username       string     `json:"username"`
	DisplayName    string     `json:"display_name"`
	AvatarURL      *string    `json:"avatar_url"`
	TotalPoints    int        `json:"total_points"`
	Level          int        `json:"level"`
	LevelName      string     `json:"level_name"`
	StreakDays     int        `json:"streak_days"`
	LastActiveDate *time.Time `json:"last_active_date,omitempty"`
	UpdatedAt      time.Time  `json:"updated_at"`
}

type LeaderboardEntry struct {
	Rank        int     `json:"rank"`
	UserID      string  `json:"user_id"`
	Username    string  `json:"username"`
	DisplayName string  `json:"display_name"`
	AvatarURL   *string `json:"avatar_url"`
	TotalPoints int     `json:"total_points"`
	Level       int     `json:"level"`
}

type Badge struct {
	ID              string     `json:"id"`
	Name            string     `json:"name"`
	Description     string     `json:"description"`
	IconURL         string     `json:"icon_url"`
	Category        string     `json:"category"`
	RequiredPoints  int        `json:"required_points"`
	IsEarned        bool       `json:"is_earned"`
	EarnedAt        *time.Time `json:"earned_at"`
	CurrentProgress int        `json:"current_progress"`
}

func LevelFromPoints(points int) (level int, name string) {
	switch {
	case points >= 1000:
		return 5, "Efsane"
	case points >= 500:
		return 4, "Uzman"
	case points >= 200:
		return 3, "Deneyimli"
	case points >= 50:
		return 2, "Gelişen"
	default:
		return 1, "Başlangıç"
	}
}
