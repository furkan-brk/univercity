package handler

import (
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/user/internal/repository"
)

type FCMHandler struct {
	repo *repository.FCMRepo
}

func NewFCMHandler(db *pgxpool.Pool) *FCMHandler {
	return &FCMHandler{repo: repository.NewFCMRepo(db)}
}

// POST /user/fcm-token
// Save or update the calling user's FCM device token.
func (h *FCMHandler) SaveToken(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)

	var body struct {
		Token      string `json:"token"`
		DeviceType string `json:"device_type"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if body.Token == "" {
		return c.Status(400).JSON(fiber.Map{"error": "token is required"})
	}
	if body.DeviceType == "" {
		body.DeviceType = "android"
	}

	if err := h.repo.UpsertToken(c.Context(), userID, body.Token, body.DeviceType); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "save token failed"})
	}

	return c.JSON(fiber.Map{"message": "token saved"})
}

// DELETE /user/fcm-token
// Delete all FCM tokens for the calling user (used on logout).
func (h *FCMHandler) DeleteToken(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)

	if err := h.repo.DeleteByUser(c.Context(), userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "delete token failed"})
	}

	return c.JSON(fiber.Map{"message": "tokens deleted"})
}
