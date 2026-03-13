package handler

import (
	"strings"

	"github.com/gofiber/fiber/v2"
	fws "github.com/gofiber/websocket/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	mw "github.com/univercity/pkg/middleware"
	"github.com/univercity/services/chat/internal/hub"
	"github.com/univercity/services/chat/internal/repository"
)

type ChatHandler struct {
	repo *repository.ChatRepo
	hub  *hub.Hub
	db   *pgxpool.Pool
}

func New(db *pgxpool.Pool, h *hub.Hub) *ChatHandler {
	return &ChatHandler{repo: repository.NewChatRepo(db), hub: h, db: db}
}

var AuthMiddleware = mw.AuthMiddleware

// WSAuthMiddleware validates token query param as Bearer for WebSocket upgrade
func WSAuthMiddleware(c *fiber.Ctx) error {
	token := c.Query("token")
	if token == "" {
		return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
	}
	c.Request().Header.Set("Authorization", "Bearer "+token)
	return mw.AuthMiddleware(c)
}

// GET /chat/conversations
func (h *ChatHandler) GetConversations(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	convs, err := h.repo.GetConversations(c.Context(), userID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch conversations failed"})
	}
	for _, conv := range convs {
		conv.IsOnline = h.hub.IsOnline(conv.ParticipantID)
	}
	return c.JSON(fiber.Map{"conversations": convs})
}

// GET /chat/conversations/:id/messages
func (h *ChatHandler) GetMessages(c *fiber.Ctx) error {
	convID := c.Params("id")
	if !mw.ValidUUID(convID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	userID := mw.CurrentUserID(c)
	limit, offset := mw.PaginationParams(c)

	msgs, err := h.repo.GetMessages(c.Context(), convID, userID, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "fetch messages failed"})
	}
	h.repo.MarkRead(c.Context(), convID, userID)
	return c.JSON(fiber.Map{"messages": msgs, "limit": limit, "offset": offset})
}

// POST /chat/conversations/:id/messages
func (h *ChatHandler) SendMessage(c *fiber.Ctx) error {
	convID := c.Params("id")
	if !mw.ValidUUID(convID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid id format"})
	}
	senderID := mw.CurrentUserID(c)

	var body struct {
		Content string `json:"content"`
		Type    string `json:"type"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if strings.TrimSpace(body.Content) == "" {
		return c.Status(400).JSON(fiber.Map{"error": "content required"})
	}
	if body.Type == "" {
		body.Type = "text"
	}

	msg, err := h.repo.CreateMessage(c.Context(), convID, senderID, body.Content, body.Type)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "send message failed: " + err.Error()})
	}

	// Push real-time event to recipient with IsMe=false
	rows, queryErr := h.db.Query(c.Context(),
		`SELECT user_id FROM conversation_participants WHERE conversation_id=$1 AND user_id != $2`,
		convID, senderID,
	)
	if queryErr == nil {
		defer rows.Close()
		for rows.Next() {
			var recipientID string
			if rows.Scan(&recipientID) == nil {
				recipientMsg := *msg
				recipientMsg.IsMe = false
				h.hub.SendToUser(recipientID, "message.new", &recipientMsg)
			}
		}
	}

	return c.Status(201).JSON(msg)
}

// POST /chat/conversations
func (h *ChatHandler) GetOrCreateConversation(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	var body struct {
		RecipientID string `json:"recipient_id"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}
	if body.RecipientID == "" {
		return c.Status(400).JSON(fiber.Map{"error": "recipient_id required"})
	}
	convID, err := h.repo.GetOrCreateConversation(c.Context(), userID, body.RecipientID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "create conversation failed"})
	}
	return c.JSON(fiber.Map{"conversation_id": convID})
}

// GET /chat/ws?token=JWT — WebSocket upgrade endpoint
func ServeWS(h *hub.Hub) fiber.Handler {
	return fws.New(func(c *fws.Conn) {
		userID, _ := c.Locals("user_id").(string)
		if userID == "" {
			c.Close()
			return
		}
		client := hub.NewClient(userID, h, c)
		h.Register(client)
		go client.WritePump()
		client.ReadPump()
	})
}
