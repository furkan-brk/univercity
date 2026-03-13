package repository

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/club/internal/domain"
)

type ClubRepo struct {
	db *pgxpool.Pool
}

func NewClubRepo(db *pgxpool.Pool) *ClubRepo { return &ClubRepo{db: db} }

func (r *ClubRepo) Create(ctx context.Context, name, description, universityID, ownerID string) (*domain.Club, error) {
	var desc *string
	if description != "" {
		desc = &description
	}
	var id string
	err := r.db.QueryRow(ctx, `
		INSERT INTO clubs (name, description, university_id, owner_id, member_count)
		VALUES ($1, $2, $3, $4, 1)
		RETURNING id
	`, name, desc, universityID, ownerID).Scan(&id)
	if err != nil {
		return nil, err
	}
	// Add creator as admin member
	_, err = r.db.Exec(ctx, `
		INSERT INTO club_members (club_id, user_id, role) VALUES ($1, $2, 'admin')
	`, id, ownerID)
	if err != nil {
		return nil, err
	}
	return r.GetByID(ctx, id, ownerID)
}

func (r *ClubRepo) GetByID(ctx context.Context, clubID, viewerID string) (*domain.Club, error) {
	var c domain.Club
	err := r.db.QueryRow(ctx, `
		SELECT id, name, description, university_id, owner_id, category, logo_url,
		       is_org_admin, is_verified, member_count, created_at
		FROM clubs WHERE id = $1
	`, clubID).Scan(&c.ID, &c.Name, &c.Description, &c.UniversityID, &c.OwnerID,
		&c.Category, &c.LogoURL, &c.IsOrgAdmin, &c.IsVerified, &c.MemberCount, &c.CreatedAt)
	if err != nil {
		return nil, err
	}
	if viewerID != "" {
		r.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM club_members WHERE club_id=$1 AND user_id=$2)`, clubID, viewerID).Scan(&c.IsMember)
	}
	return &c, nil
}

func (r *ClubRepo) List(ctx context.Context, universityID, viewerID string, limit, offset int) ([]*domain.Club, error) {
	var rows pgx.Rows
	var err error

	if universityID == "" {
		rows, err = r.db.Query(ctx, `
			SELECT id, name, description, university_id, owner_id, category, logo_url,
			       is_org_admin, is_verified, member_count, created_at
			FROM clubs
			ORDER BY member_count DESC, created_at DESC
			LIMIT $1 OFFSET $2
		`, limit, offset)
	} else {
		rows, err = r.db.Query(ctx, `
			SELECT id, name, description, university_id, owner_id, category, logo_url,
			       is_org_admin, is_verified, member_count, created_at
			FROM clubs WHERE university_id = $1
			ORDER BY member_count DESC, created_at DESC
			LIMIT $2 OFFSET $3
		`, universityID, limit, offset)
	}
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var clubs []*domain.Club
	for rows.Next() {
		var c domain.Club
		if err := rows.Scan(&c.ID, &c.Name, &c.Description, &c.UniversityID, &c.OwnerID,
			&c.Category, &c.LogoURL, &c.IsOrgAdmin, &c.IsVerified, &c.MemberCount, &c.CreatedAt); err != nil {
			return nil, err
		}
		clubs = append(clubs, &c)
	}
	if clubs == nil {
		clubs = []*domain.Club{}
	}

	// Batch check membership for viewer (instead of N+1 individual queries)
	if viewerID != "" && len(clubs) > 0 {
		ids := make([]string, len(clubs))
		for i, c := range clubs {
			ids[i] = c.ID
		}

		memberRows, err := r.db.Query(ctx,
			`SELECT club_id FROM club_members WHERE user_id = $1 AND club_id = ANY($2)`,
			viewerID, ids)
		if err == nil {
			memberSet := make(map[string]bool)
			for memberRows.Next() {
				var cid string
				memberRows.Scan(&cid)
				memberSet[cid] = true
			}
			memberRows.Close()
			for _, c := range clubs {
				c.IsMember = memberSet[c.ID]
			}
		}
	}

	return clubs, nil
}

func (r *ClubRepo) Join(ctx context.Context, clubID, userID string) error {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	if _, err := tx.Exec(ctx, `INSERT INTO club_members (club_id, user_id, role) VALUES ($1, $2, 'member') ON CONFLICT DO NOTHING`, clubID, userID); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `UPDATE clubs SET member_count = (SELECT COUNT(*) FROM club_members WHERE club_id = $1) WHERE id = $1`, clubID); err != nil {
		return err
	}
	return tx.Commit(ctx)
}

func (r *ClubRepo) Leave(ctx context.Context, clubID, userID string) error {
	// Prevent club owner from leaving
	var ownerID string
	err := r.db.QueryRow(ctx, `SELECT owner_id FROM clubs WHERE id = $1`, clubID).Scan(&ownerID)
	if err == nil && ownerID == userID {
		return fmt.Errorf("club owner cannot leave")
	}

	tx, err := r.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	if _, err := tx.Exec(ctx, `DELETE FROM club_members WHERE club_id = $1 AND user_id = $2`, clubID, userID); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `UPDATE clubs SET member_count = (SELECT COUNT(*) FROM club_members WHERE club_id = $1) WHERE id = $1`, clubID); err != nil {
		return err
	}
	return tx.Commit(ctx)
}

func (r *ClubRepo) GetMembers(ctx context.Context, clubID string, limit, offset int) ([]*domain.ClubMember, error) {
	rows, err := r.db.Query(ctx, `
		SELECT cm.club_id, cm.user_id, u.username, cm.role, cm.joined_at
		FROM club_members cm
		JOIN users u ON u.id = cm.user_id
		WHERE cm.club_id = $1
		ORDER BY cm.joined_at ASC
		LIMIT $2 OFFSET $3
	`, clubID, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var members []*domain.ClubMember
	for rows.Next() {
		var m domain.ClubMember
		if err := rows.Scan(&m.ClubID, &m.UserID, &m.Username, &m.Role, &m.JoinedAt); err != nil {
			return nil, err
		}
		members = append(members, &m)
	}
	if members == nil {
		members = []*domain.ClubMember{}
	}
	return members, nil
}
