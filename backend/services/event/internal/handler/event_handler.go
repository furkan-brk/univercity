package handler

import (
	"strings"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/event/internal/domain"
	"github.com/univercity/services/event/internal/repository"
)

type EventHandler struct {
	repo *repository.EventRepo
}

func New(db *pgxpool.Pool) *EventHandler {
	return &EventHandler{repo: repository.NewEventRepo(db)}
}

var AuthMiddleware = mw.AuthMiddleware
var OptionalAuth = mw.OptionalAuth

// POST /event/events
func (h *EventHandler) CreateEvent(c *fiber.Ctx) error {
	var body struct {
		Title        string  `json:"title"`
		Description  *string `json:"description"`
		ClubID       *string `json:"club_id"`
		Location     *string `json:"location"`
		EventDate    time.Time `json:"event_date"`
		MaxAttendees *int    `json:"max_attendees"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if strings.TrimSpace(body.Title) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "title required"})
	}

	uniID := mw.CurrentUniversityID(c)
	creatorID := mw.CurrentUserID(c)

	e := &domain.Event{
		Title:        body.Title,
		Description:  body.Description,
		ClubID:       body.ClubID,
		Location:     body.Location,
		EventDate:    body.EventDate,
		MaxAttendees: body.MaxAttendees,
	}
	if uniID != "" {
		e.UniversityID = &uniID
	}
	if creatorID != "" {
		e.CreatorID = &creatorID
	}

	created, err := h.repo.Create(c.Context(), e)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create event failed"})
	}
	return c.Status(201).JSON(created)
}

// GET /event/events?university_id=...
func (h *EventHandler) ListEvents(c *fiber.Ctx) error {
	uniID := c.Query("university_id", mw.CurrentUniversityID(c))
	viewerID := mw.CurrentUserID(c)
	limit, offset := mw.PaginationParams(c)

	events, err := h.repo.List(c.Context(), uniID, viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch events failed"})
	}
	return c.JSON(fiber.Map{"events": events, "limit": limit, "offset": offset})
}

// GET /event/events/:id
func (h *EventHandler) GetEvent(c *fiber.Ctx) error {
	eventID := c.Params("id")
	if !mw.ValidUUID(eventID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	viewerID := mw.CurrentUserID(c)

	event, err := h.repo.GetByID(c.Context(), eventID, viewerID)
	if err != nil {
		return c.Status(404).JSON(fiber.Map{"error": "event not found"})
	}
	return c.JSON(event)
}

// POST /event/events/:id/attend
func (h *EventHandler) AttendEvent(c *fiber.Ctx) error {
	eventID := c.Params("id")
	if !mw.ValidUUID(eventID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	if err := h.repo.Attend(c.Context(), eventID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "attend failed"})
	}
	return c.JSON(fiber.Map{"message": "attending"})
}

// DELETE /event/events/:id/attend
func (h *EventHandler) LeaveEvent(c *fiber.Ctx) error {
	eventID := c.Params("id")
	if !mw.ValidUUID(eventID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	if err := h.repo.Leave(c.Context(), eventID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "leave failed"})
	}
	return c.JSON(fiber.Map{"message": "left"})
}

// GET /event/events/:id/attendees
func (h *EventHandler) GetAttendees(c *fiber.Ctx) error {
	eventID := c.Params("id")
	if !mw.ValidUUID(eventID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	limit, offset := mw.PaginationParams(c)

	attendees, err := h.repo.GetAttendees(c.Context(), eventID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch attendees failed"})
	}
	return c.JSON(fiber.Map{"attendees": attendees, "limit": limit, "offset": offset})
}
