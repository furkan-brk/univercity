package repository

import (
	"context"
	"errors"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type User struct {
	ID               string
	Email            string
	UniEmail         *string
	UniEmailVerified bool
	Username         string
	DisplayName      string
	UniversityID     *string
	UniversityDomain *string
	UniversityName   *string
	Role             string
}

type UserRepo struct {
	db *pgxpool.Pool
}

func NewUserRepo(db *pgxpool.Pool) *UserRepo {
	return &UserRepo{db: db}
}

// GetUniversityIDByDomain returns the UUID of a university by its domain.
func (r *UserRepo) GetUniversityIDByDomain(ctx context.Context, domain string) (*string, error) {
	var id string
	err := r.db.QueryRow(ctx,
		"SELECT id FROM universities WHERE domain = $1", domain,
	).Scan(&id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, nil // unknown university, not fatal
		}
		return nil, err
	}
	return &id, nil
}

// UpsertUser creates a new user or returns the existing one if the email is taken.
// On conflict (email), it returns the existing user unchanged (login path).
func (r *UserRepo) UpsertUser(ctx context.Context, email, username, displayName string, universityID *string) (*User, error) {
	// Try insert first
	var u User
	err := r.db.QueryRow(ctx, `
		INSERT INTO users (email, username, display_name, university_id, role)
		VALUES ($1, $2, $3, $4, 'user')
		ON CONFLICT (email) DO UPDATE
			SET updated_at = NOW()
		RETURNING id, email, uni_email, uni_email_verified, username, display_name, university_id, role
	`, email, username, displayName, universityID).Scan(
		&u.ID, &u.Email, &u.UniEmail, &u.UniEmailVerified,
		&u.Username, &u.DisplayName, &u.UniversityID, &u.Role,
	)
	if err != nil {
		return nil, err
	}

	// Fetch university details if linked
	if u.UniversityID != nil {
		err = r.db.QueryRow(ctx,
			"SELECT domain, name FROM universities WHERE id = $1", *u.UniversityID,
		).Scan(&u.UniversityDomain, &u.UniversityName)
		if err != nil && !errors.Is(err, pgx.ErrNoRows) {
			return nil, err
		}
	}

	return &u, nil
}

// GetByID returns a user by their UUID.
func (r *UserRepo) GetByID(ctx context.Context, userID string) (*User, error) {
	var u User
	err := r.db.QueryRow(ctx, `
		SELECT id, email, uni_email, uni_email_verified, username, display_name, university_id, role
		FROM users WHERE id = $1
	`, userID).Scan(
		&u.ID, &u.Email, &u.UniEmail, &u.UniEmailVerified,
		&u.Username, &u.DisplayName, &u.UniversityID, &u.Role,
	)
	if err != nil {
		return nil, err
	}
	return &u, nil
}

// UpdateUniversityLink links an edu.tr email to an existing user (for Gmail users).
func (r *UserRepo) UpdateUniversityLink(ctx context.Context, userID, uniEmail string, universityID *string) error {
	_, err := r.db.Exec(ctx, `
		UPDATE users
		SET uni_email = $1, uni_email_verified = true, university_id = $2, updated_at = NOW()
		WHERE id = $3
	`, uniEmail, universityID, userID)
	return err
}
