package handler

import (
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/content/internal/repository"
)

type StoryHandler struct {
	repo *repository.StoryRepo
	db   *pgxpool.Pool
}

func NewStoryHandler(db *pgxpool.Pool) *StoryHandler {
	return &StoryHandler{repo: repository.NewStoryRepo(db), db: db}
}

// POST /content/stories
func (h *StoryHandler) CreateStory(c *fiber.Ctx) error {
	var body struct {
		MediaURL string `json:"media_url"`
		Type     string `json:"type"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if body.MediaURL == "" {
		return c.Status(400).JSON(fiber.Map{"error": "media_url required"})
	}
	if body.Type == "" {
		body.Type = "image"
	}

	userID := mw.CurrentUserID(c)
	story, err := h.repo.CreateStory(c.Context(), userID, mw.CurrentUniversityID(c), body.MediaURL, body.Type)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create story failed: " + err.Error()})
	}

	// Award gamification points for story creation (non-blocking)
	addPoints(h.db, userID, 5)

	return c.Status(201).JSON(story)
}

// GET /content/stories?university_id=...
func (h *StoryHandler) GetActiveStories(c *fiber.Ctx) error {
	uniID := c.Query("university_id", mw.CurrentUniversityID(c))
	viewerID := mw.CurrentUserID(c)

	stories, err := h.repo.GetActiveStories(c.Context(), uniID, viewerID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch stories failed"})
	}
	return c.JSON(fiber.Map{"stories": stories})
}

// GET /content/stories/:id
func (h *StoryHandler) GetStory(c *fiber.Ctx) error {
	storyID := c.Params("id")
	if !mw.ValidUUID(storyID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	viewerID := mw.CurrentUserID(c)

	story, err := h.repo.GetByID(c.Context(), storyID, viewerID)
	if err != nil {
		return c.Status(404).JSON(fiber.Map{"error": "story not found"})
	}
	return c.JSON(story)
}

// POST /content/stories/:id/view
func (h *StoryHandler) ViewStory(c *fiber.Ctx) error {
	storyID := c.Params("id")
	if !mw.ValidUUID(storyID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	if err := h.repo.ViewStory(c.Context(), storyID, userID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "view failed"})
	}
	return c.JSON(fiber.Map{"message": "viewed"})
}
