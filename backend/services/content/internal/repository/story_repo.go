package repository

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/content/internal/domain"
)

type StoryRepo struct {
	db *pgxpool.Pool
}

func NewStoryRepo(db *pgxpool.Pool) *StoryRepo { return &StoryRepo{db: db} }

func (r *StoryRepo) CreateStory(ctx context.Context, authorID, universityID, mediaURL, storyType string) (*domain.Story, error) {
	var uniID *string
	if universityID != "" {
		uniID = &universityID
	}
	var id string
	err := r.db.QueryRow(ctx, `
		INSERT INTO stories (author_id, university_id, media_url, type)
		VALUES ($1, $2, $3, $4)
		RETURNING id
	`, authorID, uniID, mediaURL, storyType).Scan(&id)
	if err != nil {
		return nil, err
	}
	return r.GetByID(ctx, id, authorID)
}

func (r *StoryRepo) GetByID(ctx context.Context, storyID, viewerID string) (*domain.Story, error) {
	var s domain.Story
	err := r.db.QueryRow(ctx, `
		SELECT s.id, s.author_id, u.username, u.avatar_url, s.university_id,
		       s.media_url, s.type, s.view_count, s.expires_at, s.created_at
		FROM stories s
		JOIN users u ON u.id = s.author_id
		WHERE s.id = $1
	`, storyID).Scan(
		&s.ID, &s.AuthorID, &s.AuthorUsername, &s.AuthorAvatarURL, &s.UniversityID,
		&s.MediaURL, &s.Type, &s.ViewCount, &s.ExpiresAt, &s.CreatedAt,
	)
	if err != nil {
		return nil, err
	}
	if viewerID != "" {
		r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM story_views WHERE story_id=$1 AND user_id=$2)`, storyID, viewerID).Scan(&s.IsViewed)
	}
	return &s, nil
}

func (r *StoryRepo) GetActiveStories(ctx context.Context, universityID, viewerID string) ([]*domain.Story, error) {
	rows, err := r.db.Query(ctx, `
		SELECT s.id, s.author_id, u.username, u.avatar_url, s.university_id,
		       s.media_url, s.type, s.view_count, s.expires_at, s.created_at
		FROM stories s
		JOIN users u ON u.id = s.author_id
		WHERE s.university_id = $1 AND s.expires_at > NOW()
		ORDER BY s.created_at DESC
	`, universityID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var stories []*domain.Story
	for rows.Next() {
		var s domain.Story
		err := rows.Scan(
			&s.ID, &s.AuthorID, &s.AuthorUsername, &s.AuthorAvatarURL, &s.UniversityID,
			&s.MediaURL, &s.Type, &s.ViewCount, &s.ExpiresAt, &s.CreatedAt,
		)
		if err != nil {
			return nil, err
		}
		if viewerID != "" {
			r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM story_views WHERE story_id=$1 AND user_id=$2)`, s.ID, viewerID).Scan(&s.IsViewed)
		}
		stories = append(stories, &s)
	}
	if stories == nil {
		stories = []*domain.Story{}
	}
	return stories, nil
}

func (r *StoryRepo) ViewStory(ctx context.Context, storyID, userID string) error {
	_, err := r.db.Exec(ctx, `
		INSERT INTO story_views (story_id, user_id) VALUES ($1, $2) ON CONFLICT DO NOTHING
	`, storyID, userID)
	if err != nil {
		return err
	}
	r.db.Exec(ctx, `UPDATE stories SET view_count = (SELECT COUNT(*) FROM story_views WHERE story_id = $1) WHERE id = $1`, storyID)
	return nil
}
