package repository

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/event/internal/domain"
)

type EventRepo struct {
	db *pgxpool.Pool
}

func NewEventRepo(db *pgxpool.Pool) *EventRepo { return &EventRepo{db: db} }

func (r *EventRepo) Create(ctx context.Context, e *domain.Event) (*domain.Event, error) {
	var id string
	err := r.db.QueryRow(ctx, `
		INSERT INTO events (title, description, university_id, club_id, organizer_id, location, start_date, end_date, max_attendees, image_url)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
		RETURNING id
	`, e.Title, e.Description, e.UniversityID, e.ClubID, e.OrganizerID, e.Location, e.StartDate, e.EndDate, e.MaxAttendees, e.ImageURL).Scan(&id)
	if err != nil {
		return nil, err
	}
	return r.GetByID(ctx, id, e.OrganizerID)
}

func (r *EventRepo) GetByID(ctx context.Context, eventID, viewerID string) (*domain.Event, error) {
	var e domain.Event
	err := r.db.QueryRow(ctx, `
		SELECT id, title, description, university_id, club_id, organizer_id, location,
		       start_date, end_date, max_attendees, attendee_count, image_url, created_at
		FROM events WHERE id = $1
	`, eventID).Scan(&e.ID, &e.Title, &e.Description, &e.UniversityID, &e.ClubID, &e.OrganizerID,
		&e.Location, &e.StartDate, &e.EndDate, &e.MaxAttendees, &e.AttendeeCount, &e.ImageURL, &e.CreatedAt)
	if err != nil {
		return nil, err
	}
	if viewerID != "" {
		r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM event_attendees WHERE event_id=$1 AND user_id=$2)`, eventID, viewerID).Scan(&e.IsAttending)
	}
	return &e, nil
}

func (r *EventRepo) List(ctx context.Context, universityID, viewerID string, limit, offset int) ([]*domain.Event, error) {
	rows, err := r.db.Query(ctx, `
		SELECT id, title, description, university_id, club_id, organizer_id, location,
		       start_date, end_date, max_attendees, attendee_count, image_url, created_at
		FROM events WHERE university_id = $1
		ORDER BY start_date ASC
		LIMIT $2 OFFSET $3
	`, universityID, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var events []*domain.Event
	for rows.Next() {
		var e domain.Event
		if err := rows.Scan(&e.ID, &e.Title, &e.Description, &e.UniversityID, &e.ClubID, &e.OrganizerID,
			&e.Location, &e.StartDate, &e.EndDate, &e.MaxAttendees, &e.AttendeeCount, &e.ImageURL, &e.CreatedAt); err != nil {
			return nil, err
		}
		if viewerID != "" {
			r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM event_attendees WHERE event_id=$1 AND user_id=$2)`, e.ID, viewerID).Scan(&e.IsAttending)
		}
		events = append(events, &e)
	}
	if events == nil {
		events = []*domain.Event{}
	}
	return events, nil
}

func (r *EventRepo) Attend(ctx context.Context, eventID, userID string) error {
	_, err := r.db.Exec(ctx, `
		INSERT INTO event_attendees (event_id, user_id) VALUES ($1, $2) ON CONFLICT DO NOTHING
	`, eventID, userID)
	if err != nil {
		return err
	}
	_, err = r.db.Exec(ctx, `UPDATE events SET attendee_count = (SELECT COUNT(*) FROM event_attendees WHERE event_id = $1) WHERE id = $1`, eventID)
	return err
}

func (r *EventRepo) Leave(ctx context.Context, eventID, userID string) error {
	_, err := r.db.Exec(ctx, `DELETE FROM event_attendees WHERE event_id = $1 AND user_id = $2`, eventID, userID)
	if err != nil {
		return err
	}
	_, err = r.db.Exec(ctx, `UPDATE events SET attendee_count = (SELECT COUNT(*) FROM event_attendees WHERE event_id = $1) WHERE id = $1`, eventID)
	return err
}

func (r *EventRepo) GetAttendees(ctx context.Context, eventID string, limit, offset int) ([]*domain.EventAttendee, error) {
	rows, err := r.db.Query(ctx, `
		SELECT ea.event_id, ea.user_id, u.username, ea.created_at
		FROM event_attendees ea
		JOIN users u ON u.id = ea.user_id
		WHERE ea.event_id = $1
		ORDER BY ea.created_at ASC
		LIMIT $2 OFFSET $3
	`, eventID, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var attendees []*domain.EventAttendee
	for rows.Next() {
		var a domain.EventAttendee
		if err := rows.Scan(&a.EventID, &a.UserID, &a.Username, &a.CreatedAt); err != nil {
			return nil, err
		}
		attendees = append(attendees, &a)
	}
	if attendees == nil {
		attendees = []*domain.EventAttendee{}
	}
	return attendees, nil
}
