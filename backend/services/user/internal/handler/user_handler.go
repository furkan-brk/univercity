package handler

import (
	"os"
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/golang-jwt/jwt/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/user/internal/repository"
)

type UserHandler struct {
	repo *repository.UserRepo
}

func New(db *pgxpool.Pool) *UserHandler {
	return &UserHandler{repo: repository.NewUserRepo(db)}
}

// ─── JWT middleware ───────────────────────────────────────────────────────────

type jwtClaims struct {
	UserID       string `json:"user_id"`
	UniversityID string `json:"university_id"`
	Role         string `json:"role"`
	Username     string `json:"username"`
	jwt.RegisteredClaims
}

func jwtSecret() []byte {
	s := os.Getenv("JWT_SECRET")
	if s == "" {
		s = "changeme-in-production"
	}
	return []byte(s)
}

func AuthMiddleware(c *fiber.Ctx) error {
	auth := c.Get("Authorization")
	if !strings.HasPrefix(auth, "Bearer ") {
		return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
	}
	tokenStr := strings.TrimPrefix(auth, "Bearer ")

	token, err := jwt.ParseWithClaims(tokenStr, &jwtClaims{}, func(t *jwt.Token) (interface{}, error) {
		if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, fiber.ErrUnauthorized
		}
		return jwtSecret(), nil
	})
	if err != nil || !token.Valid {
		return c.Status(401).JSON(fiber.Map{"error": "invalid token"})
	}

	claims := token.Claims.(*jwtClaims)
	c.Locals("user_id", claims.UserID)
	c.Locals("username", claims.Username)
	return c.Next()
}

func currentUserID(c *fiber.Ctx) string {
	if v, ok := c.Locals("user_id").(string); ok {
		return v
	}
	return ""
}

// ─── Handlers ────────────────────────────────────────────────────────────────

// GET /user/me
func (h *UserHandler) GetMe(c *fiber.Ctx) error {
	id := currentUserID(c)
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
	id := currentUserID(c)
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
	followerID := currentUserID(c)
	followeeID := c.Params("id")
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
	followerID := currentUserID(c)
	followeeID := c.Params("id")
	if err := h.repo.Unfollow(c.Context(), followerID, followeeID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "unfollow failed"})
	}
	return c.JSON(fiber.Map{"message": "unfollowed"})
}

// GET /user/:id/follow  (is following check)
func (h *UserHandler) IsFollowing(c *fiber.Ctx) error {
	followerID := currentUserID(c)
	followeeID := c.Params("id")
	following, err := h.repo.IsFollowing(c.Context(), followerID, followeeID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "check failed"})
	}
	return c.JSON(fiber.Map{"is_following": following})
}

// GET /user/search?q=...
func (h *UserHandler) Search(c *fiber.Ctx) error {
	q := strings.TrimSpace(c.Query("q"))
	if q == "" {
		return c.JSON(fiber.Map{"users": []interface{}{}})
	}
	users, err := h.repo.SearchUsers(c.Context(), q, 20)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "search failed"})
	}
	if users == nil {
		return c.JSON(fiber.Map{"users": []interface{}{}})
	}
	return c.JSON(fiber.Map{"users": users})
}
