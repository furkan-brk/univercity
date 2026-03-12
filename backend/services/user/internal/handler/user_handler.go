package handler

import (
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/user/internal/repository"
)

type UserHandler struct {
	repo *repository.UserRepo
}

func New(db *pgxpool.Pool) *UserHandler {
	return &UserHandler{repo: repository.NewUserRepo(db)}
}

var AuthMiddleware = mw.AuthMiddleware

// GET /user/me
func (h *UserHandler) GetMe(c *fiber.Ctx) error {
	id := mw.CurrentUserID(c)
	user, err := h.repo.GetByID(c.Context(), id)
	if err != nil || user == nil {
		return c.Status(404).JSON(fiber.Map{"error": "user not found"})
	}
	return c.JSON(user)
}

// GET /user/:username
func (h *UserHandler) GetByUsername(c *fiber.Ctx) error {
	username := c.Params("username")
	user, err := h.repo.GetByUsername(c.Context(), username)
	if err != nil || user == nil {
		return c.Status(404).JSON(fiber.Map{"error": "user not found"})
	}
	return c.JSON(user)
}

// PUT /user/me
func (h *UserHandler) UpdateMe(c *fiber.Ctx) error {
	id := mw.CurrentUserID(c)
	var body struct {
		DisplayName string `json:"display_name"`
		Bio         string `json:"bio"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}

	user, err := h.repo.UpdateProfile(c.Context(), id, body.DisplayName, body.Bio)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "update failed"})
	}
	return c.JSON(user)
}

// POST /user/:id/follow
func (h *UserHandler) Follow(c *fiber.Ctx) error {
	followerID := mw.CurrentUserID(c)
	followeeID := c.Params("id")
	if !mw.ValidUUID(followeeID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	if followerID == followeeID {
		return c.Status(400).JSON(fiber.Map{"error": "cannot follow yourself"})
	}
	if err := h.repo.Follow(c.Context(), followerID, followeeID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "follow failed"})
	}
	return c.JSON(fiber.Map{"message": "followed"})
}

// DELETE /user/:id/follow
func (h *UserHandler) Unfollow(c *fiber.Ctx) error {
	followerID := mw.CurrentUserID(c)
	followeeID := c.Params("id")
	if !mw.ValidUUID(followeeID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	if err := h.repo.Unfollow(c.Context(), followerID, followeeID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "unfollow failed"})
	}
	return c.JSON(fiber.Map{"message": "unfollowed"})
}

// GET /user/:id/follow
func (h *UserHandler) IsFollowing(c *fiber.Ctx) error {
	followerID := mw.CurrentUserID(c)
	followeeID := c.Params("id")
	if !mw.ValidUUID(followeeID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	following, err := h.repo.IsFollowing(c.Context(), followerID, followeeID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "check failed"})
	}
	return c.JSON(fiber.Map{"is_following": following})
}

// GET /user/universities
func (h *UserHandler) GetUniversities(c *fiber.Ctx) error {
	unis, err := h.repo.GetUniversities(c.Context())
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch universities failed"})
	}
	return c.JSON(unis)
}

// GET /user/search?q=...
func (h *UserHandler) Search(c *fiber.Ctx) error {
	q := strings.TrimSpace(c.Query("q"))
	if q == "" {
		return c.JSON(fiber.Map{"users": []any{}})
	}
	users, err := h.repo.SearchUsers(c.Context(), q, 20)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "search failed"})
	}
	if users == nil {
		return c.JSON(fiber.Map{"users": []any{}})
	}
	return c.JSON(fiber.Map{"users": users})
}
