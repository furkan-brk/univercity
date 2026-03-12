package repository

import (
	"context"
	"errors"
	"log"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/user/internal/domain"
)

type UserRepo struct {
	db *pgxpool.Pool
}

func NewUserRepo(db *pgxpool.Pool) *UserRepo { return &UserRepo{db: db} }

const userSelectSQL = `
	SELECT
		u.id, u.email, u.uni_email, u.uni_email_verified,
		u.username, u.display_name, u.bio, u.avatar_url,
		u.university_id, u.role,
		univ.name, univ.domain,
		(SELECT COUNT(*) FROM follows WHERE followee_id = u.id),
		(SELECT COUNT(*) FROM follows WHERE follower_id = u.id),
		(SELECT COUNT(*) FROM posts WHERE author_id = u.id)
	FROM users u
	LEFT JOIN universities univ ON univ.id = u.university_id
`

func scanUser(row pgx.Row) (*domain.User, error) {
	var u domain.User
	err := row.Scan(
		&u.ID, &u.Email, &u.UniEmail, &u.UniEmailVerified,
		&u.Username, &u.DisplayName, &u.Bio, &u.AvatarURL,
		&u.UniversityID, &u.Role,
		&u.UniversityName, &u.UniversityDomain,
		&u.Followers, &u.Following, &u.Posts,
	)
	if err != nil {
		return nil, err
	}
	return &u, nil
}

func (r *UserRepo) GetByID(ctx context.Context, id string) (*domain.User, error) {
	row := r.db.QueryRow(ctx, userSelectSQL+" WHERE u.id = $1", id)
	u, err := scanUser(row)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	return u, err
}

func (r *UserRepo) GetByUsername(ctx context.Context, username string) (*domain.User, error) {
	row := r.db.QueryRow(ctx, userSelectSQL+" WHERE u.username = $1", username)
	u, err := scanUser(row)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	return u, err
}

func (r *UserRepo) UpdateProfile(ctx context.Context, id, displayName, bio string) (*domain.User, error) {
	_, err := r.db.Exec(ctx, `
		UPDATE users SET display_name = $1, bio = $2, updated_at = NOW() WHERE id = $3
	`, displayName, bio, id)
	if err != nil {
		return nil, err
	}
	return r.GetByID(ctx, id)
}

func (r *UserRepo) Follow(ctx context.Context, followerID, followeeID string) error {
	_, err := r.db.Exec(ctx, `
		INSERT INTO follows (follower_id, followee_id) VALUES ($1, $2)
		ON CONFLICT DO NOTHING
	`, followerID, followeeID)
	if err != nil {
		return err
	}
	// Add follow notification (best-effort)
	if _, err := r.db.Exec(ctx, `INSERT INTO notifications (user_id, type, actor_id) VALUES ($1, 'follow', $2)`, followeeID, followerID); err != nil {
		log.Printf("WARNING: follow notification insert failed: %v", err)
	}
	return nil
}

func (r *UserRepo) Unfollow(ctx context.Context, followerID, followeeID string) error {
	_, err := r.db.Exec(ctx, `
		DELETE FROM follows WHERE follower_id = $1 AND followee_id = $2
	`, followerID, followeeID)
	return err
}

func (r *UserRepo) IsFollowing(ctx context.Context, followerID, followeeID string) (bool, error) {
	var exists bool
	err := r.db.QueryRow(ctx, `
		SELECT EXISTS(SELECT 1 FROM follows WHERE follower_id = $1 AND followee_id = $2)
	`, followerID, followeeID).Scan(&exists)
	return exists, err
}

// GetUniversities returns all universities ordered by name.
func (r *UserRepo) GetUniversities(ctx context.Context) ([]map[string]any, error) {
	rows, err := r.db.Query(ctx, `
		SELECT id, name, short_name, domain, city, logo_url
		FROM universities
		ORDER BY name
	`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var unis []map[string]any
	for rows.Next() {
		var id, name string
		var shortName, domain, city, logoURL *string
		if err := rows.Scan(&id, &name, &shortName, &domain, &city, &logoURL); err != nil {
			return nil, err
		}
		uni := map[string]any{
			"id":   id,
			"name": name,
		}
		if shortName != nil {
			uni["short_name"] = *shortName
		}
		if domain != nil {
			uni["domain"] = *domain
		}
		if city != nil {
			uni["city"] = *city
		}
		if logoURL != nil {
			uni["logo_url"] = *logoURL
		}
		unis = append(unis, uni)
	}
	if unis == nil {
		unis = []map[string]any{}
	}
	return unis, nil
}

func (r *UserRepo) SearchUsers(ctx context.Context, query string, limit int) ([]*domain.User, error) {
	rows, err := r.db.Query(ctx, userSelectSQL+`
		WHERE u.username ILIKE $1 OR u.display_name ILIKE $1
		ORDER BY u.username LIMIT $2
	`, "%"+query+"%", limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var users []*domain.User
	for rows.Next() {
		u, err := scanUser(rows)
		if err != nil {
			return nil, err
		}
		users = append(users, u)
	}
	return users, nil
}

