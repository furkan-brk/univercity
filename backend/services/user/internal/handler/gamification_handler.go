package handler

import (
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/user/internal/repository"
)

type GamificationHandler struct {
	repo *repository.GamificationRepo
}

func NewGamificationHandler(db *pgxpool.Pool) *GamificationHandler {
	return &GamificationHandler{repo: repository.NewGamificationRepo(db)}
}

// GET /user/gamification/points
func (h *GamificationHandler) GetPoints(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	points, err := h.repo.GetPoints(c.Context(), userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch points failed"})
	}
	return c.JSON(points)
}

// GET /user/gamification/leaderboard
func (h *GamificationHandler) GetLeaderboard(c *fiber.Ctx) error {
	universityID := c.Query("university_id", mw.CurrentUniversityID(c))
	limit, _ := mw.PaginationParams(c)
	if limit <= 0 {
		limit = 20
	}

	entries, err := h.repo.GetLeaderboard(c.Context(), universityID, limit)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch leaderboard failed"})
	}
	return c.JSON(fiber.Map{"leaderboard": entries})
}

// GET /user/gamification/my-rank
func (h *GamificationHandler) GetMyRank(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	universityID := c.Query("university_id", mw.CurrentUniversityID(c))

	entry, err := h.repo.GetMyRank(c.Context(), userID, universityID)
	if err != nil {
		return c.JSON(fiber.Map{})
	}
	return c.JSON(entry)
}

// GET /user/gamification/badges
func (h *GamificationHandler) GetBadges(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	badges, err := h.repo.GetMyBadges(c.Context(), userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch badges failed"})
	}
	return c.JSON(fiber.Map{"badges": badges})
}
