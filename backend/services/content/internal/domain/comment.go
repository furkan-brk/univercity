package domain

import "time"

type Comment struct {
	ID                string    `json:"id"`
	PostID            string    `json:"post_id"`
	AuthorID          string    `json:"author_id"`
	AuthorUsername    string    `json:"author_username"`
	AuthorDisplayName string    `json:"author_display_name"`
	AuthorAvatarURL   *string   `json:"author_avatar_url"`
	Content           string    `json:"content"`
	LikeCount         int       `json:"like_count"`
	IsLiked           bool      `json:"is_liked"`
	CreatedAt         time.Time `json:"created_at"`
}
