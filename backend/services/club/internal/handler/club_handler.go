package handler

import (
	"os"
	"strconv"
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/golang-jwt/jwt/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/club/internal/repository"
)

type ClubHandler struct {
	repo *repository.ClubRepo
}

func New(db *pgxpool.Pool) *ClubHandler {
	return &ClubHandler{repo: repository.NewClubRepo(db)}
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
	c.Locals("university_id", claims.UniversityID)
	c.Locals("username", claims.Username)
	return c.Next()
}

func OptionalAuth(c *fiber.Ctx) error {
	auth := c.Get("Authorization")
	if strings.HasPrefix(auth, "Bearer ") {
		tokenStr := strings.TrimPrefix(auth, "Bearer ")
		token, err := jwt.ParseWithClaims(tokenStr, &jwtClaims{}, func(t *jwt.Token) (interface{}, error) {
			return jwtSecret(), nil
		})
		if err == nil && token.Valid {
			claims := token.Claims.(*jwtClaims)
			c.Locals("user_id", claims.UserID)
			c.Locals("university_id", claims.UniversityID)
		}
	}
	return c.Next()
}

func currentUserID(c *fiber.Ctx) string {
	if v, ok := c.Locals("user_id").(string); ok {
		return v
	}
	return ""
}

func currentUniversityID(c *fiber.Ctx) string {
	if v, ok := c.Locals("university_id").(string); ok {
		return v
	}
	return ""
}

func paginationParams(c *fiber.Ctx) (limit, offset int) {
	limit, _ = strconv.Atoi(c.Query("limit", "20"))
	offset, _ = strconv.Atoi(c.Query("offset", "0"))
	if limit <= 0 || limit > 50 {
		limit = 20
	}
	return
}

// ─── Handlers ────────────────────────────────────────────────────────────────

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

	uniID := currentUniversityID(c)
	if uniID == "" {
		return c.Status(400).JSON(fiber.Map{"error": "university_id required"})
	}

	club, err := h.repo.Create(c.Context(), body.Name, body.Description, uniID, currentUserID(c))
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create club failed: " + err.Error()})
	}
	return c.Status(201).JSON(club)
}

// GET /club/clubs?university_id=...
func (h *ClubHandler) ListClubs(c *fiber.Ctx) error {
	uniID := c.Query("university_id", currentUniversityID(c))
	viewerID := currentUserID(c)
	limit, offset := paginationParams(c)

	clubs, err := h.repo.List(c.Context(), uniID, viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch clubs failed"})
	}
	return c.JSON(fiber.Map{"clubs": clubs, "limit": limit, "offset": offset})
}

// GET /club/clubs/:id
func (h *ClubHandler) GetClub(c *fiber.Ctx) error {
	clubID := c.Params("id")
	viewerID := currentUserID(c)

	club, err := h.repo.GetByID(c.Context(), clubID, viewerID)
	if err != nil {
		return c.Status(404).JSON(fiber.Map{"error": "club not found"})
	}
	return c.JSON(club)
}

// POST /club/clubs/:id/join
func (h *ClubHandler) JoinClub(c *fiber.Ctx) error {
	clubID := c.Params("id")
	userID := currentUserID(c)

	if err := h.repo.Join(c.Context(), clubID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "join failed"})
	}
	return c.JSON(fiber.Map{"message": "joined"})
}

// DELETE /club/clubs/:id/join
func (h *ClubHandler) LeaveClub(c *fiber.Ctx) error {
	clubID := c.Params("id")
	userID := currentUserID(c)

	if err := h.repo.Leave(c.Context(), clubID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "leave failed"})
	}
	return c.JSON(fiber.Map{"message": "left"})
}

// GET /club/clubs/:id/members
func (h *ClubHandler) GetMembers(c *fiber.Ctx) error {
	clubID := c.Params("id")
	limit, offset := paginationParams(c)

	members, err := h.repo.GetMembers(c.Context(), clubID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch members failed"})
	}
	return c.JSON(fiber.Map{"members": members, "limit": limit, "offset": offset})
}
