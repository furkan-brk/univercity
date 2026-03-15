package domain

import "time"

type Blog struct {
	ID                string    `json:"id"`
	AuthorID          string    `json:"author_id"`
	AuthorUsername    string    `json:"author_username"`
	AuthorDisplayName string    `json:"author_display_name"`
	AuthorAvatarURL   *string   `json:"author_avatar_url,omitempty"`
	Title             string    `json:"title"`
	Content           string    `json:"content"`
	Summary           *string   `json:"summary,omitempty"`
	CoverImageURL     *string   `json:"cover_image_url,omitempty"`
	Category          string    `json:"category"`
	Tags              []string  `json:"tags"`
	ReadTimeMinutes   int       `json:"read_time_minutes"`
	LikeCount         int       `json:"like_count"`
	CommentCount      int       `json:"comment_count"`
	SaveCount         int       `json:"save_count"`
	IsLiked           bool      `json:"is_liked"`
	IsSaved           bool      `json:"is_saved"`
	IsPublished       bool      `json:"is_published"`
	UniversityID      *string   `json:"university_id,omitempty"`
	UniversityName    *string   `json:"university_name,omitempty"`
	CreatedAt         time.Time `json:"created_at"`
	UpdatedAt         time.Time `json:"updated_at"`
}
