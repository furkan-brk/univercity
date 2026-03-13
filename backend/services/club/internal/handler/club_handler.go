package handler

import (
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/club/internal/repository"
)

type ClubHandler struct {
	repo *repository.ClubRepo
}

func New(db *pgxpool.Pool) *ClubHandler {
	return &ClubHandler{repo: repository.NewClubRepo(db)}
}

var AuthMiddleware = mw.AuthMiddleware
var OptionalAuth = mw.OptionalAuth

// POST /club/clubs
func (h *ClubHandler) CreateClub(c *fiber.Ctx) error {
	var body struct {
		Name        string `json:"name"`
		Description string `json:"description"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if strings.TrimSpace(body.Name) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "name required"})
	}

	uniID := mw.CurrentUniversityID(c)
	if uniID == "" {
		return c.Status(400).JSON(fiber.Map{"error": "Kulüp oluşturmak için önce üniversitenizi bağlamalısınız"})
	}

	club, err := h.repo.Create(c.Context(), body.Name, body.Description, uniID, mw.CurrentUserID(c))
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create club failed: " + err.Error()})
	}
	return c.Status(201).JSON(club)
}

// GET /club/clubs?university_id=...
func (h *ClubHandler) ListClubs(c *fiber.Ctx) error {
	uniID := c.Query("university_id", mw.CurrentUniversityID(c))
	viewerID := mw.CurrentUserID(c)
	limit, offset := mw.PaginationParams(c)

	clubs, err := h.repo.List(c.Context(), uniID, viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch clubs failed"})
	}
	return c.JSON(fiber.Map{"clubs": clubs, "limit": limit, "offset": offset})
}

// GET /club/clubs/:id
func (h *ClubHandler) GetClub(c *fiber.Ctx) error {
	clubID := c.Params("id")
	if !mw.ValidUUID(clubID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	viewerID := mw.CurrentUserID(c)

	club, err := h.repo.GetByID(c.Context(), clubID, viewerID)
	if err != nil {
		return c.Status(404).JSON(fiber.Map{"error": "club not found"})
	}
	return c.JSON(club)
}

// POST /club/clubs/:id/join
func (h *ClubHandler) JoinClub(c *fiber.Ctx) error {
	clubID := c.Params("id")
	if !mw.ValidUUID(clubID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	if err := h.repo.Join(c.Context(), clubID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "join failed"})
	}
	return c.JSON(fiber.Map{"message": "joined"})
}

// DELETE /club/clubs/:id/join
func (h *ClubHandler) LeaveClub(c *fiber.Ctx) error {
	clubID := c.Params("id")
	if !mw.ValidUUID(clubID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	if err := h.repo.Leave(c.Context(), clubID, userID); err != nil {
		if err.Error() == "club owner cannot leave" {
			return c.Status(400).JSON(fiber.Map{"error": "Kulüp sahibi ayrılamaz"})
		}
		return c.Status(500).JSON(fiber.Map{"error": "leave failed"})
	}
	return c.JSON(fiber.Map{"message": "left"})
}

// GET /club/clubs/:id/members
func (h *ClubHandler) GetMembers(c *fiber.Ctx) error {
	clubID := c.Params("id")
	if !mw.ValidUUID(clubID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	limit, offset := mw.PaginationParams(c)

	members, err := h.repo.GetMembers(c.Context(), clubID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch members failed"})
	}
	return c.JSON(fiber.Map{"members": members, "limit": limit, "offset": offset})
}
