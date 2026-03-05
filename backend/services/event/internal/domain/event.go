package domain

import "time"

type Event struct {
	ID            string     `json:"id"`
	Title         string     `json:"title"`
	Description   *string    `json:"description,omitempty"`
	UniversityID  string     `json:"university_id"`
	ClubID        *string    `json:"club_id,omitempty"`
	OrganizerID   string     `json:"organizer_id"`
	Location      *string    `json:"location,omitempty"`
	StartDate     time.Time  `json:"start_date"`
	EndDate       *time.Time `json:"end_date,omitempty"`
	MaxAttendees  *int       `json:"max_attendees,omitempty"`
	AttendeeCount int        `json:"attendee_count"`
	ImageURL      *string    `json:"image_url,omitempty"`
	CreatedAt     time.Time  `json:"created_at"`
	IsAttending   bool       `json:"is_attending"`
}

type EventAttendee struct {
	EventID   string    `json:"event_id"`
	UserID    string    `json:"user_id"`
	Username  string    `json:"username"`
	CreatedAt time.Time `json:"created_at"`
}
