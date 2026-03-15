package handler

import (
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/content/internal/repository"
)

type PostHandler struct {
	repo *repository.PostRepo
	db   *pgxpool.Pool
}

func New(db *pgxpool.Pool) *PostHandler {
	return &PostHandler{repo: repository.NewPostRepo(db), db: db}
}

// Re-export middleware functions for use in main.go
var AuthMiddleware = mw.AuthMiddleware
var OptionalAuth = mw.OptionalAuth

// POST /content/posts
func (h *PostHandler) CreatePost(c *fiber.Ctx) error {
	var body struct {
		Type         string   `json:"type"`
		Content      string   `json:"content"`
		Scope        string   `json:"scope"`
		Tags         []string `json:"tags"`
		ImageURL     string   `json:"image_url"`
		Latitude     *float64 `json:"latitude"`
		Longitude    *float64 `json:"longitude"`
		LocationName string   `json:"location_name"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if strings.TrimSpace(body.Content) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "content required"})
	}
	if body.Type == "" {
		body.Type = "tweet"
	}
	if body.Scope == "" {
		body.Scope = "in_university"
	}
	if body.Tags == nil {
		body.Tags = []string{}
	}

	userID := mw.CurrentUserID(c)
	post, err := h.repo.CreatePost(c.Context(),
		userID,
		mw.CurrentUniversityID(c),
		body.Type, body.Content, body.Scope, body.Tags,
		body.ImageURL, body.Latitude, body.Longitude, body.LocationName,
	)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create post failed: " + err.Error()})
	}

	// Award gamification points for post creation (non-blocking)
	addPoints(h.db, userID, 10)

	return c.Status(201).JSON(post)
}

// GET /content/posts/feed?scope=in_university|between
func (h *PostHandler) GetFeed(c *fiber.Ctx) error {
	scope := c.Query("scope", "in_university")
	limit, offset := mw.PaginationParams(c)
	viewerID := mw.CurrentUserID(c)
	uniID := mw.CurrentUniversityID(c)

	var posts any
	var err error

	if scope == "between" {
		posts, err = h.repo.GetFeedBetween(c.Context(), viewerID, limit, offset)
	} else {
		posts, err = h.repo.GetFeedInUniversity(c.Context(), uniID, viewerID, limit, offset)
	}
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "feed fetch failed"})
	}
	return c.JSON(fiber.Map{"posts": posts, "limit": limit, "offset": offset})
}

// GET /content/posts/:id
func (h *PostHandler) GetPost(c *fiber.Ctx) error {
	postID := c.Params("id")
	if !mw.ValidUUID(postID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	viewerID := mw.CurrentUserID(c)

	post, err := h.repo.GetByID(c.Context(), postID, viewerID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch failed"})
	}
	if post == nil {
		return c.Status(404).JSON(fiber.Map{"error": "post not found"})
	}
	return c.JSON(post)
}

// GET /content/posts/trending?limit=&offset=
func (h *PostHandler) GetTrendingPosts(c *fiber.Ctx) error {
	limit, offset := mw.PaginationParams(c)
	viewerID := mw.CurrentUserID(c)

	posts, err := h.repo.GetTrendingPosts(c.Context(), viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "trending fetch failed"})
	}
	return c.JSON(fiber.Map{"posts": posts, "limit": limit, "offset": offset})
}

// GET /content/posts/search?q=&limit=&offset=
func (h *PostHandler) SearchPosts(c *fiber.Ctx) error {
	q := strings.TrimSpace(c.Query("q"))
	if q == "" {
		return c.JSON(fiber.Map{"posts": []any{}})
	}
	limit, offset := mw.PaginationParams(c)
	viewerID := mw.CurrentUserID(c)

	posts, err := h.repo.SearchPosts(c.Context(), q, viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "search failed"})
	}
	return c.JSON(fiber.Map{"posts": posts, "limit": limit, "offset": offset})
}

// GET /content/tags/trending?limit=
func (h *PostHandler) GetTrendingTags(c *fiber.Ctx) error {
	limit := c.QueryInt("limit", 20)
	tags, err := h.repo.GetTrendingTags(c.Context(), limit)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "trending tags fetch failed"})
	}
	return c.JSON(tags)
}

// POST /content/posts/:id/like
func (h *PostHandler) LikePost(c *fiber.Ctx) error {
	postID := c.Params("id")
	if !mw.ValidUUID(postID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	liked, count, err := h.repo.LikePost(c.Context(), postID, userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "like failed"})
	}
	return c.JSON(fiber.Map{"liked": liked, "like_count": count})
}

// GET /content/posts/user/:user_id
func (h *PostHandler) GetUserPosts(c *fiber.Ctx) error {
	authorID := c.Params("user_id")
	viewerID := mw.CurrentUserID(c)
	limit, offset := mw.PaginationParams(c)

	posts, err := h.repo.GetUserPosts(c.Context(), authorID, viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch failed"})
	}
	return c.JSON(fiber.Map{"posts": posts})
}

// POST /content/posts/:id/save
func (h *PostHandler) SavePost(c *fiber.Ctx) error {
	postID := c.Params("id")
	if !mw.ValidUUID(postID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	saved, count, err := h.repo.SavePost(c.Context(), postID, userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "save failed"})
	}
	return c.JSON(fiber.Map{"saved": saved, "save_count": count})
}
