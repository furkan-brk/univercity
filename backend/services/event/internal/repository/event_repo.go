package repository

import (
	"context"
	"log"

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
		INSERT INTO events (title, description, university_id, club_id, creator_id, location, event_date, max_attendees)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
		RETURNING id
	`, e.Title, e.Description, e.UniversityID, e.ClubID, e.CreatorID, e.Location, e.EventDate, e.MaxAttendees).Scan(&id)
	if err != nil {
		return nil, err
	}
	creatorID := ""
	if e.CreatorID != nil {
		creatorID = *e.CreatorID
	}
	return r.GetByID(ctx, id, creatorID)
}

func (r *EventRepo) GetByID(ctx context.Context, eventID, viewerID string) (*domain.Event, error) {
	var e domain.Event
	err := r.db.QueryRow(ctx, `
		SELECT id, title, description, university_id, club_id, creator_id, location,
		       event_date, max_attendees, attendee_count, image_url, created_at
		FROM events WHERE id = $1
	`, eventID).Scan(&e.ID, &e.Title, &e.Description, &e.UniversityID, &e.ClubID, &e.CreatorID,
		&e.Location, &e.EventDate, &e.MaxAttendees, &e.AttendeeCount, &e.ImageURL, &e.CreatedAt)
	if err != nil {
		return nil, err
	}
	if viewerID != "" {
		if err := r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM event_attendees WHERE event_id=$1 AND user_id=$2)`, eventID, viewerID).Scan(&e.IsAttending); err != nil {
			log.Printf("warn: attendance check failed for event=%s user=%s: %v", eventID, viewerID, err)
		}
	}
	return &e, nil
}

func (r *EventRepo) List(ctx context.Context, universityID, viewerID string, limit, offset int) ([]*domain.Event, error) {
	var query string
	var args []any
	if universityID != "" {
		query = `
		SELECT id, title, description, university_id, club_id, creator_id, location,
		       event_date, max_attendees, attendee_count, image_url, created_at
		FROM events WHERE university_id = $1
		ORDER BY event_date ASC
		LIMIT $2 OFFSET $3`
		args = []any{universityID, limit, offset}
	} else {
		query = `
		SELECT id, title, description, university_id, club_id, creator_id, location,
		       event_date, max_attendees, attendee_count, image_url, created_at
		FROM events
		ORDER BY event_date ASC
		LIMIT $1 OFFSET $2`
		args = []any{limit, offset}
	}
	rows, err := r.db.Query(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var events []*domain.Event
	for rows.Next() {
		var e domain.Event
		if err := rows.Scan(&e.ID, &e.Title, &e.Description, &e.UniversityID, &e.ClubID, &e.CreatorID,
			&e.Location, &e.EventDate, &e.MaxAttendees, &e.AttendeeCount, &e.ImageURL, &e.CreatedAt); err != nil {
			return nil, err
		}
		events = append(events, &e)
	}
	if events == nil {
		events = []*domain.Event{}
	}

	// Batch check attendance for viewer (instead of N+1 individual queries)
	if viewerID != "" && len(events) > 0 {
		ids := make([]string, len(events))
		for i, e := range events {
			ids[i] = e.ID
		}

		attendRows, err := r.db.Query(ctx,
			`SELECT event_id FROM event_attendees WHERE user_id = $1 AND event_id = ANY($2)`,
			viewerID, ids)
		if err == nil {
			attendSet := make(map[string]bool)
			for attendRows.Next() {
				var eid string
				attendRows.Scan(&eid)
				attendSet[eid] = true
			}
			attendRows.Close()
			for _, e := range events {
				e.IsAttending = attendSet[e.ID]
			}
		}
	}

	return events, nil
}

func (r *EventRepo) Attend(ctx context.Context, eventID, userID string) error {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	_, err = tx.Exec(ctx, `INSERT INTO event_attendees (event_id, user_id) VALUES ($1, $2) ON CONFLICT DO NOTHING`, eventID, userID)
	if err != nil {
		return err
	}
	_, err = tx.Exec(ctx, `UPDATE events SET attendee_count = (SELECT COUNT(*) FROM event_attendees WHERE event_id = $1) WHERE id = $1`, eventID)
	if err != nil {
		return err
	}
	return tx.Commit(ctx)
}

func (r *EventRepo) Leave(ctx context.Context, eventID, userID string) error {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	_, err = tx.Exec(ctx, `DELETE FROM event_attendees WHERE event_id = $1 AND user_id = $2`, eventID, userID)
	if err != nil {
		return err
	}
	_, err = tx.Exec(ctx, `UPDATE events SET attendee_count = (SELECT COUNT(*) FROM event_attendees WHERE event_id = $1) WHERE id = $1`, eventID)
	if err != nil {
		return err
	}
	return tx.Commit(ctx)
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
