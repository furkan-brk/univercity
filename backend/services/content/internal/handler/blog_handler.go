package handler

import (
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/content/internal/repository"
)

type BlogHandler struct {
	repo *repository.BlogRepo
	db   *pgxpool.Pool
}

func NewBlogHandler(db *pgxpool.Pool) *BlogHandler {
	return &BlogHandler{repo: repository.NewBlogRepo(db), db: db}
}

// POST /content/blogs
func (h *BlogHandler) CreateBlog(c *fiber.Ctx) error {
	var body struct {
		Title         string   `json:"title"`
		Content       string   `json:"content"`
		Summary       string   `json:"summary"`
		CoverImageURL string   `json:"cover_image_url"`
		Category      string   `json:"category"`
		Tags          []string `json:"tags"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if strings.TrimSpace(body.Title) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "title required"})
	}
	if strings.TrimSpace(body.Content) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "content required"})
	}
	if body.Category == "" {
		body.Category = "general"
	}
	if body.Tags == nil {
		body.Tags = []string{}
	}

	// Calculate read time: words / 200, minimum 1 minute
	readTime := max(len(strings.Fields(body.Content))/200, 1)

	authorID := mw.CurrentUserID(c)
	username := mw.CurrentUsername(c)
	universityID := mw.CurrentUniversityID(c)

	var summary *string
	if body.Summary != "" {
		summary = &body.Summary
	}
	var coverURL *string
	if body.CoverImageURL != "" {
		coverURL = &body.CoverImageURL
	}

	created, err := h.repo.CreateBlog(c.Context(),
		authorID, username, universityID,
		body.Title, body.Content, summary, coverURL,
		body.Category, body.Tags, readTime,
	)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create blog failed: " + err.Error()})
	}

	// Award gamification points for blog creation (non-blocking)
	addPoints(h.db, authorID, 20)

	return c.Status(201).JSON(created)
}

// GET /content/blogs?category=&university_id=&author_id=&limit=&offset=
func (h *BlogHandler) ListBlogs(c *fiber.Ctx) error {
	category := c.Query("category")
	universityID := c.Query("university_id")
	authorID := c.Query("author_id")
	limit, offset := mw.PaginationParams(c)
	viewerID := mw.CurrentUserID(c)

	blogs, err := h.repo.ListBlogs(c.Context(), category, universityID, authorID, limit, offset, viewerID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch blogs failed"})
	}
	return c.JSON(fiber.Map{"blogs": blogs, "limit": limit, "offset": offset})
}

// GET /content/blogs/:id
func (h *BlogHandler) GetBlog(c *fiber.Ctx) error {
	blogID := c.Params("id")
	if !mw.ValidUUID(blogID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	viewerID := mw.CurrentUserID(c)

	blog, err := h.repo.GetBlogByID(c.Context(), blogID, viewerID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch blog failed"})
	}
	if blog == nil {
		return c.Status(404).JSON(fiber.Map{"error": "blog not found"})
	}
	return c.JSON(blog)
}

// PUT /content/blogs/:id
func (h *BlogHandler) UpdateBlog(c *fiber.Ctx) error {
	blogID := c.Params("id")
	if !mw.ValidUUID(blogID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	authorID := mw.CurrentUserID(c)

	var body struct {
		Title         string   `json:"title"`
		Content       string   `json:"content"`
		Summary       string   `json:"summary"`
		CoverImageURL string   `json:"cover_image_url"`
		Category      string   `json:"category"`
		Tags          []string `json:"tags"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if strings.TrimSpace(body.Title) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "title required"})
	}
	if strings.TrimSpace(body.Content) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "content required"})
	}
	if body.Category == "" {
		body.Category = "general"
	}
	if body.Tags == nil {
		body.Tags = []string{}
	}

	readTime := max(len(strings.Fields(body.Content))/200, 1)

	var summary *string
	if body.Summary != "" {
		summary = &body.Summary
	}
	var coverURL *string
	if body.CoverImageURL != "" {
		coverURL = &body.CoverImageURL
	}

	blog, err := h.repo.UpdateBlog(c.Context(), blogID, authorID, body.Title, body.Content, summary, body.Category, body.Tags, coverURL, readTime)
	if err != nil {
		if err.Error() == "blog not found or not the author" {
			return c.Status(403).JSON(fiber.Map{"error": err.Error()})
		}
		return c.Status(500).JSON(fiber.Map{"error": "update blog failed: " + err.Error()})
	}
	return c.JSON(blog)
}

// DELETE /content/blogs/:id
func (h *BlogHandler) DeleteBlog(c *fiber.Ctx) error {
	blogID := c.Params("id")
	if !mw.ValidUUID(blogID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	authorID := mw.CurrentUserID(c)

	if err := h.repo.DeleteBlog(c.Context(), blogID, authorID); err != nil {
		if err.Error() == "blog not found or not the author" {
			return c.Status(403).JSON(fiber.Map{"error": err.Error()})
		}
		return c.Status(500).JSON(fiber.Map{"error": "delete blog failed"})
	}
	return c.JSON(fiber.Map{"message": "deleted"})
}

// POST /content/blogs/:id/like
func (h *BlogHandler) ToggleLike(c *fiber.Ctx) error {
	blogID := c.Params("id")
	if !mw.ValidUUID(blogID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	liked, count, err := h.repo.ToggleLike(c.Context(), blogID, userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "like failed"})
	}
	return c.JSON(fiber.Map{"liked": liked, "like_count": count})
}

// POST /content/blogs/:id/save
func (h *BlogHandler) ToggleSave(c *fiber.Ctx) error {
	blogID := c.Params("id")
	if !mw.ValidUUID(blogID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	saved, count, err := h.repo.ToggleSave(c.Context(), blogID, userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "save failed"})
	}
	return c.JSON(fiber.Map{"saved": saved, "save_count": count})
}

// GET /content/blogs/featured?limit=
func (h *BlogHandler) GetFeaturedBlogs(c *fiber.Ctx) error {
	limit := c.QueryInt("limit", 10)
	if limit <= 0 || limit > 50 {
		limit = 10
	}
	viewerID := mw.CurrentUserID(c)

	blogs, err := h.repo.GetFeaturedBlogs(c.Context(), limit, viewerID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch featured blogs failed"})
	}
	return c.JSON(fiber.Map{"blogs": blogs})
}
