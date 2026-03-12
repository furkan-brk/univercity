package domain

import "time"

type Notification struct {
	ID            string    `json:"id"`
	UserID        string    `json:"user_id"`
	Type          string    `json:"type"`
	ActorID       string    `json:"actor_id"`
	ActorName     string    `json:"actor_name"`
	ActorAvatar   *string   `json:"actor_avatar,omitempty"`
	TargetID      *string   `json:"target_id,omitempty"`
	TargetPreview *string   `json:"target_preview,omitempty"`
	IsRead        bool      `json:"is_read"`
	CreatedAt     time.Time `json:"created_at"`
}

type ActivityStats struct {
	NewFollowers int `json:"new_followers"`
	Unfollowed   int `json:"unfollowed"`
}
