package handler

import (
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/user/internal/repository"
)

type ActivityHandler struct {
	repo *repository.ActivityRepo
}

func NewActivityHandler(db *pgxpool.Pool) *ActivityHandler {
	return &ActivityHandler{repo: repository.NewActivityRepo(db)}
}

// GET /activity/notifications?type=...&limit=&offset=
func (h *ActivityHandler) GetNotifications(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	filterType := c.Query("type", "")
	limit, offset := mw.PaginationParams(c)

	notifications, err := h.repo.GetNotifications(c.Context(), userID, filterType, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch notifications failed"})
	}
	return c.JSON(fiber.Map{"notifications": notifications})
}

// GET /activity/stats
func (h *ActivityHandler) GetStats(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	stats, err := h.repo.GetStats(c.Context(), userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch stats failed"})
	}
	return c.JSON(stats)
}

// POST /activity/notifications/:id/read
func (h *ActivityHandler) MarkAsRead(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	notifID := c.Params("id")
	if !mw.ValidUUID(notifID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	if err := h.repo.MarkAsRead(c.Context(), notifID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "mark read failed"})
	}
	return c.JSON(fiber.Map{"message": "marked as read"})
}
