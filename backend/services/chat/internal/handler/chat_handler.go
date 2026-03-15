package handler

import (
	"context"
	"log"
	"strings"
	"time"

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

	// Send delivery confirmation to the sender via WebSocket
	h.hub.SendToUser(senderID, "message_delivered", fiber.Map{
		"message_id":      msg.ID,
		"conversation_id": convID,
	})

	// Push real-time event to recipient(s) with IsMe=false
	recipients := h.getOtherParticipants(c.Context(), convID, senderID)
	for _, recipientID := range recipients {
		recipientMsg := *msg
		recipientMsg.IsMe = false
		h.hub.SendToUser(recipientID, "message_new", &recipientMsg)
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

// GET /chat/online/:user_id — check if a user is currently connected via WebSocket
func (h *ChatHandler) GetOnlineStatus(c *fiber.Ctx) error {
	userID := c.Params("user_id")
	if !mw.ValidUUID(userID) {
		return c.Status(400).JSON(fiber.Map{"error": "invalid user_id format"})
	}
	return c.JSON(fiber.Map{
		"user_id":   userID,
		"is_online": h.hub.IsOnline(userID),
	})
}

// GET /chat/ws?token=JWT — WebSocket upgrade endpoint
func ServeWS(h *hub.Hub, chatHandler *ChatHandler) fiber.Handler {
	return fws.New(func(c *fws.Conn) {
		userID, _ := c.Locals("user_id").(string)
		if userID == "" {
			c.Close()
			return
		}
		client := hub.NewClient(userID, h, c)

		// Wire up incoming message handler for typing/read events
		client.SetMessageHandler(func(uid string, msg hub.IncomingMessage) {
			chatHandler.handleWSMessage(uid, msg)
		})

		h.Register(client)
		go client.WritePump()
		client.ReadPump()
	})
}

// handleWSMessage processes typed messages from the WebSocket client.
func (h *ChatHandler) handleWSMessage(userID string, msg hub.IncomingMessage) {
	switch msg.Type {
	case "typing":
		h.handleTypingEvent(userID, msg.ConversationID)
	case "read":
		h.handleReadReceipt(userID, msg.ConversationID, msg.MessageID)
	default:
		log.Printf("ws: unknown message type '%s' from user %s", msg.Type, userID)
	}
}

// handleTypingEvent broadcasts a typing indicator to other participants.
func (h *ChatHandler) handleTypingEvent(userID, conversationID string) {
	if conversationID == "" {
		return
	}
	recipients := h.getOtherParticipants(context.Background(), conversationID, userID)
	for _, recipientID := range recipients {
		h.hub.SendToUser(recipientID, "typing", fiber.Map{
			"conversation_id": conversationID,
			"user_id":         userID,
		})
	}
}

// handleReadReceipt marks a specific message as read and notifies the sender.
func (h *ChatHandler) handleReadReceipt(userID, conversationID, messageID string) {
	if conversationID == "" || messageID == "" {
		return
	}

	// Update the message's read_at timestamp in the database
	senderID, readAt, err := h.repo.MarkMessageRead(context.Background(), messageID, conversationID, userID)
	if err != nil {
		log.Printf("ws: read receipt error: %v", err)
		return
	}

	// Notify the original sender that their message was read
	if senderID != "" {
		h.hub.SendToUser(senderID, "message_read", fiber.Map{
			"message_id":      messageID,
			"conversation_id": conversationID,
			"reader_id":       userID,
			"read_at":         readAt.Format(time.RFC3339),
		})
	}
}

// getOtherParticipants returns user IDs of all participants in a conversation
// except the given excludeUserID.
func (h *ChatHandler) getOtherParticipants(ctx context.Context, conversationID, excludeUserID string) []string {
	rows, err := h.db.Query(ctx,
		`SELECT user_id FROM conversation_participants WHERE conversation_id=$1 AND user_id != $2`,
		conversationID, excludeUserID,
	)
	if err != nil {
		return nil
	}
	defer rows.Close()

	var ids []string
	for rows.Next() {
		var id string
		if rows.Scan(&id) == nil {
			ids = append(ids, id)
		}
	}
	return ids
}
