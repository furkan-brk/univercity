package domain

import "time"

type Story struct {
	ID              string    `json:"id"`
	AuthorID        string    `json:"author_id"`
	AuthorUsername  string    `json:"author_username"`
	AuthorAvatarURL *string   `json:"author_avatar_url,omitempty"`
	UniversityID    *string   `json:"university_id,omitempty"`
	MediaURL        string    `json:"media_url"`
	Type            string    `json:"type"`
	ViewCount       int       `json:"view_count"`
	IsViewed        bool      `json:"is_viewed"`
	ExpiresAt       time.Time `json:"expires_at"`
	CreatedAt       time.Time `json:"created_at"`
}
