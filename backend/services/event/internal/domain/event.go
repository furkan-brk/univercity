package domain

import "time"

type Event struct {
	ID           string  `json:"id"`
	Title        string  `json:"title"`
	Description  *string `json:"description,omitempty"`
	UniversityID *string `json:"university_id,omitempty"`
	ClubID       *string `json:"club_id,omitempty"`
	CreatorID    *string `json:"creator_id,omitempty"`
	Location     *string `json:"location,omitempty"`
	EventDate    time.Time `json:"event_date"`
	MaxAttendees  *int    `json:"max_attendees,omitempty"`
	AttendeeCount int    `json:"attendee_count"`
	ImageURL      *string `json:"image_url,omitempty"`
	CreatedAt     time.Time `json:"created_at"`
	// Computed fields (not in DB)
	IsAttending   bool `json:"is_attending"`
}

type EventAttendee struct {
	EventID   string    `json:"event_id"`
	UserID    string    `json:"user_id"`
	Username  string    `json:"username"`
	CreatedAt time.Time `json:"created_at"`
}
