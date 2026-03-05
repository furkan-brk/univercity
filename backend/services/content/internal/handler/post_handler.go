package handler

import (
	"os"
	"strconv"
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/golang-jwt/jwt/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/content/internal/repository"
)

type PostHandler struct {
	repo *repository.PostRepo
}

func New(db *pgxpool.Pool) *PostHandler {
	return &PostHandler{repo: repository.NewPostRepo(db)}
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

// AuthMiddleware validates Bearer JWT and stores user claims in context locals.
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

// OptionalAuth parses JWT if present but doesn't require it.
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

// POST /content/posts
func (h *PostHandler) CreatePost(c *fiber.Ctx) error {
	var body struct {
		Type    string   `json:"type"`
		Content string   `json:"content"`
		Scope   string   `json:"scope"`
		Tags    []string `json:"tags"`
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

	post, err := h.repo.CreatePost(c.Context(),
		currentUserID(c),
		currentUniversityID(c),
		body.Type, body.Content, body.Scope, body.Tags,
	)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create post failed: " + err.Error()})
	}
	return c.Status(201).JSON(post)
}

// GET /content/posts/feed?scope=in_university|between
func (h *PostHandler) GetFeed(c *fiber.Ctx) error {
	scope := c.Query("scope", "in_university")
	limit, offset := paginationParams(c)
	viewerID := currentUserID(c)
	uniID := currentUniversityID(c)

	var posts interface{}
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
	viewerID := currentUserID(c)

	post, err := h.repo.GetByID(c.Context(), postID, viewerID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch failed"})
	}
	if post == nil {
		return c.Status(404).JSON(fiber.Map{"error": "post not found"})
	}
	return c.JSON(post)
}

// POST /content/posts/:id/like
func (h *PostHandler) LikePost(c *fiber.Ctx) error {
	postID := c.Params("id")
	userID := currentUserID(c)

	liked, count, err := h.repo.LikePost(c.Context(), postID, userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "like failed"})
	}
	return c.JSON(fiber.Map{"liked": liked, "like_count": count})
}

// GET /content/posts/user/:username (user's posts)
func (h *PostHandler) GetUserPosts(c *fiber.Ctx) error {
	authorID := c.Params("user_id")
	viewerID := currentUserID(c)
	limit, offset := paginationParams(c)

	posts, err := h.repo.GetUserPosts(c.Context(), authorID, viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch failed"})
	}
	return c.JSON(fiber.Map{"posts": posts})
}
