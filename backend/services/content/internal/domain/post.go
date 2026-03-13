package domain

import "time"

type Post struct {
	ID                 string    `json:"id"`
	AuthorID           string    `json:"author_id"`
	AuthorUsername     string    `json:"author_username"`
	AuthorDisplayName  string    `json:"author_display_name"`
	AuthorAvatarURL    *string   `json:"author_avatar_url,omitempty"`
	UniversityID       *string   `json:"university_id,omitempty"`
	UniversityName     *string   `json:"university_name,omitempty"`
	Type               string    `json:"type"`
	Content            *string   `json:"content,omitempty"`
	MediaURLs          []string  `json:"media_urls"`
	Tags               []string  `json:"tags"`
	LikeCount          int       `json:"like_count"`
	CommentCount       int       `json:"comment_count"`
	SaveCount          int       `json:"save_count"`
	IsLiked            bool      `json:"is_liked"`
	IsSaved            bool      `json:"is_saved"`
	Scope              string    `json:"scope"`
	IsOrganicFeatured  bool      `json:"is_organic_featured"`
	IsManualFeatured   bool      `json:"is_manual_featured"`
	Latitude           *float64  `json:"latitude,omitempty"`
	Longitude          *float64  `json:"longitude,omitempty"`
	LocationName       *string   `json:"location_name,omitempty"`
	CreatedAt          time.Time `json:"created_at"`
}
