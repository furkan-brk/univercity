package handler

import (
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/golang-jwt/jwt/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/event/internal/domain"
	"github.com/univercity/services/event/internal/repository"
)

type EventHandler struct {
	repo *repository.EventRepo
}

func New(db *pgxpool.Pool) *EventHandler {
	return &EventHandler{repo: repository.NewEventRepo(db)}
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

// POST /event/events
func (h *EventHandler) CreateEvent(c *fiber.Ctx) error {
	var body struct {
		Title        string     `json:"title"`
		Description  *string    `json:"description"`
		ClubID       *string    `json:"club_id"`
		Location     *string    `json:"location"`
		StartDate    time.Time  `json:"start_date"`
		EndDate      *time.Time `json:"end_date"`
		MaxAttendees *int       `json:"max_attendees"`
		ImageURL     *string    `json:"image_url"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if strings.TrimSpace(body.Title) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "title required"})
	}

	uniID := currentUniversityID(c)
	if uniID == "" {
		return c.Status(400).JSON(fiber.Map{"error": "university_id required"})
	}

	e := &domain.Event{
		Title:        body.Title,
		Description:  body.Description,
		UniversityID: uniID,
		ClubID:       body.ClubID,
		OrganizerID:  currentUserID(c),
		Location:     body.Location,
		StartDate:    body.StartDate,
		EndDate:      body.EndDate,
		MaxAttendees: body.MaxAttendees,
		ImageURL:     body.ImageURL,
	}

	created, err := h.repo.Create(c.Context(), e)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create event failed: " + err.Error()})
	}
	return c.Status(201).JSON(created)
}

// GET /event/events?university_id=...
func (h *EventHandler) ListEvents(c *fiber.Ctx) error {
	uniID := c.Query("university_id", currentUniversityID(c))
	viewerID := currentUserID(c)
	limit, offset := paginationParams(c)

	events, err := h.repo.List(c.Context(), uniID, viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch events failed"})
	}
	return c.JSON(fiber.Map{"events": events, "limit": limit, "offset": offset})
}

// GET /event/events/:id
func (h *EventHandler) GetEvent(c *fiber.Ctx) error {
	eventID := c.Params("id")
	viewerID := currentUserID(c)

	event, err := h.repo.GetByID(c.Context(), eventID, viewerID)
	if err != nil {
		return c.Status(404).JSON(fiber.Map{"error": "event not found"})
	}
	return c.JSON(event)
}

// POST /event/events/:id/attend
func (h *EventHandler) AttendEvent(c *fiber.Ctx) error {
	eventID := c.Params("id")
	userID := currentUserID(c)

	if err := h.repo.Attend(c.Context(), eventID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "attend failed"})
	}
	return c.JSON(fiber.Map{"message": "attending"})
}

// DELETE /event/events/:id/attend
func (h *EventHandler) LeaveEvent(c *fiber.Ctx) error {
	eventID := c.Params("id")
	userID := currentUserID(c)

	if err := h.repo.Leave(c.Context(), eventID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "leave failed"})
	}
	return c.JSON(fiber.Map{"message": "left"})
}

// GET /event/events/:id/attendees
func (h *EventHandler) GetAttendees(c *fiber.Ctx) error {
	eventID := c.Params("id")
	limit, offset := paginationParams(c)

	attendees, err := h.repo.GetAttendees(c.Context(), eventID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch attendees failed"})
	}
	return c.JSON(fiber.Map{"attendees": attendees, "limit": limit, "offset": offset})
}
