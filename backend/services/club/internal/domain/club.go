package domain

import "time"

type Club struct {
	ID           string    `json:"id"`
	Name         string    `json:"name"`
	Description  *string   `json:"description,omitempty"`
	UniversityID *string   `json:"university_id,omitempty"`
	OwnerID      *string   `json:"owner_id,omitempty"`
	Category     *string   `json:"category,omitempty"`
	LogoURL      *string   `json:"logo_url,omitempty"`
	IsOrgAdmin   bool      `json:"is_org_admin"`
	IsVerified   bool      `json:"is_verified"`
	MemberCount  int       `json:"member_count"`
	CreatedAt    time.Time `json:"created_at"`
	IsMember     bool      `json:"is_member"`
}

type ClubMember struct {
	ClubID   string    `json:"club_id"`
	UserID   string    `json:"user_id"`
	Username string    `json:"username"`
	Role     string    `json:"role"`
	JoinedAt time.Time `json:"joined_at"`
}
