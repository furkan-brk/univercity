package handler

import (
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/content/internal/repository"
)

type CommentHandler struct {
	repo *repository.CommentRepo
	db   *pgxpool.Pool
}

func NewCommentHandler(db *pgxpool.Pool) *CommentHandler {
	return &CommentHandler{repo: repository.NewCommentRepo(db), db: db}
}

// GET /content/posts/:id/comments
func (h *CommentHandler) GetComments(c *fiber.Ctx) error {
	postID := c.Params("id")
	if !mw.ValidUUID(postID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	viewerID := mw.CurrentUserID(c)
	limit, offset := mw.PaginationParams(c)

	comments, err := h.repo.GetComments(c.Context(), postID, viewerID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch comments failed"})
	}
	return c.JSON(fiber.Map{"comments": comments, "limit": limit, "offset": offset})
}

// POST /content/posts/:id/comments
func (h *CommentHandler) CreateComment(c *fiber.Ctx) error {
	postID := c.Params("id")
	if !mw.ValidUUID(postID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	authorID := mw.CurrentUserID(c)

	var body struct {
		Content string `json:"content"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if strings.TrimSpace(body.Content) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "content required"})
	}

	comment, err := h.repo.CreateComment(c.Context(), postID, authorID, body.Content)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create comment failed: " + err.Error()})
	}

	// Award gamification points for comment creation (non-blocking)
	addPoints(h.db, authorID, 5)

	return c.Status(201).JSON(comment)
}

// POST /content/posts/:id/comments/:cid/like
func (h *CommentHandler) LikeComment(c *fiber.Ctx) error {
	commentID := c.Params("cid")
	if !mw.ValidUUID(commentID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)

	liked, count, err := h.repo.LikeComment(c.Context(), commentID, userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "like failed"})
	}
	return c.JSON(fiber.Map{"liked": liked, "like_count": count})
}

// DELETE /content/posts/:id/comments/:cid
func (h *CommentHandler) DeleteComment(c *fiber.Ctx) error {
	commentID := c.Params("cid")
	if !mw.ValidUUID(commentID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	authorID := mw.CurrentUserID(c)

	if err := h.repo.DeleteComment(c.Context(), commentID, authorID); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "delete failed"})
	}
	return c.JSON(fiber.Map{"message": "deleted"})
}
