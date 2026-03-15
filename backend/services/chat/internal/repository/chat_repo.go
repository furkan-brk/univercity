package repository

import (
	"context"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/chat/internal/domain"
)

type ChatRepo struct {
	db *pgxpool.Pool
}

func NewChatRepo(db *pgxpool.Pool) *ChatRepo { return &ChatRepo{db: db} }

// GetOrCreateConversation finds or creates a 1-1 conversation between two users.
func (r *ChatRepo) GetOrCreateConversation(ctx context.Context, userAID, userBID string) (string, error) {
	var id string
	err := r.db.QueryRow(ctx, `
		SELECT c.id FROM conversations c
		JOIN conversation_participants cp1 ON cp1.conversation_id = c.id AND cp1.user_id = $1
		JOIN conversation_participants cp2 ON cp2.conversation_id = c.id AND cp2.user_id = $2
		LIMIT 1
	`, userAID, userBID).Scan(&id)

	if err == nil {
		return id, nil
	}
	if err != pgx.ErrNoRows {
		return "", err
	}

	// Create new conversation
	if err := r.db.QueryRow(ctx, `INSERT INTO conversations DEFAULT VALUES RETURNING id`).Scan(&id); err != nil {
		return "", err
	}
	r.db.Exec(ctx, `INSERT INTO conversation_participants (conversation_id, user_id) VALUES ($1, $2), ($1, $3)`, id, userAID, userBID)
	return id, nil
}

// GetConversations returns all conversations for a user.
func (r *ChatRepo) GetConversations(ctx context.Context, userID string) ([]*domain.Conversation, error) {
	rows, err := r.db.Query(ctx, `
		SELECT c.id, other.id as participant_id, other.display_name, other.avatar_url,
			last_msg.content as last_message, last_msg.created_at as last_message_time,
			COALESCE(unread.cnt, 0) as unread_count,
			c.updated_at
		FROM conversations c
		JOIN conversation_participants cp ON cp.conversation_id = c.id AND cp.user_id = $1
		JOIN conversation_participants other_cp ON other_cp.conversation_id = c.id AND other_cp.user_id != $1
		JOIN users other ON other.id = other_cp.user_id
		LEFT JOIN LATERAL (
			SELECT content, created_at FROM messages
			WHERE conversation_id = c.id ORDER BY created_at DESC LIMIT 1
		) last_msg ON true
		LEFT JOIN LATERAL (
			SELECT COUNT(*) as cnt FROM messages
			WHERE conversation_id = c.id AND sender_id != $1 AND read_at IS NULL
		) unread ON true
		ORDER BY COALESCE(last_msg.created_at, c.updated_at) DESC
	`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var convs []*domain.Conversation
	for rows.Next() {
		var conv domain.Conversation
		if err := rows.Scan(
			&conv.ID, &conv.ParticipantID, &conv.ParticipantName, &conv.ParticipantAvatar,
			&conv.LastMessage, &conv.LastMessageTime,
			&conv.UnreadCount, &conv.UpdatedAt,
		); err != nil {
			return nil, err
		}
		convs = append(convs, &conv)
	}
	if convs == nil {
		convs = []*domain.Conversation{}
	}
	return convs, nil
}

// GetMessages returns paginated messages for a conversation.
func (r *ChatRepo) GetMessages(ctx context.Context, conversationID, viewerID string, limit, offset int) ([]*domain.Message, error) {
	rows, err := r.db.Query(ctx, `
		SELECT m.id, m.conversation_id, m.sender_id, u.username,
			m.content, m.type, m.read_at, m.created_at
		FROM messages m
		JOIN users u ON u.id = m.sender_id
		WHERE m.conversation_id = $1
		ORDER BY m.created_at DESC
		LIMIT $2 OFFSET $3
	`, conversationID, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var msgs []*domain.Message
	for rows.Next() {
		var m domain.Message
		if err := rows.Scan(&m.ID, &m.ConversationID, &m.SenderID, &m.SenderUsername, &m.Content, &m.Type, &m.ReadAt, &m.CreatedAt); err != nil {
			return nil, err
		}
		m.IsMe = m.SenderID == viewerID
		if m.ReadAt != nil {
			m.Status = "read"
		} else {
			m.Status = "sent"
		}
		msgs = append(msgs, &m)
	}
	if msgs == nil {
		msgs = []*domain.Message{}
	}
	return msgs, nil
}

// CreateMessage inserts a message and updates conversation timestamp.
func (r *ChatRepo) CreateMessage(ctx context.Context, conversationID, senderID, content, msgType string) (*domain.Message, error) {
	var m domain.Message
	err := r.db.QueryRow(ctx, `
		INSERT INTO messages (conversation_id, sender_id, content, type)
		VALUES ($1, $2, $3, $4)
		RETURNING id, conversation_id, sender_id, content, type, read_at, created_at
	`, conversationID, senderID, content, msgType).Scan(
		&m.ID, &m.ConversationID, &m.SenderID, &m.Content, &m.Type, &m.ReadAt, &m.CreatedAt,
	)
	if err != nil {
		return nil, err
	}
	r.db.Exec(ctx, `UPDATE conversations SET updated_at = NOW() WHERE id = $1`, conversationID)
	// Fetch sender username
	r.db.QueryRow(ctx, `SELECT username FROM users WHERE id=$1`, senderID).Scan(&m.SenderUsername)
	m.IsMe = true
	m.Status = "sent"
	return &m, nil
}

// MarkRead marks all messages in conversation as read for a specific user.
func (r *ChatRepo) MarkRead(ctx context.Context, conversationID, userID string) error {
	_, err := r.db.Exec(ctx, `
		UPDATE messages SET read_at = NOW()
		WHERE conversation_id = $1 AND sender_id != $2 AND read_at IS NULL
	`, conversationID, userID)
	return err
}

// MarkMessageRead marks a single message as read and returns the sender ID and read timestamp.
// Only marks the message if the reader is NOT the sender (can't read your own message).
func (r *ChatRepo) MarkMessageRead(ctx context.Context, messageID, conversationID, readerID string) (senderID string, readAt time.Time, err error) {
	err = r.db.QueryRow(ctx, `
		UPDATE messages SET read_at = NOW()
		WHERE id = $1 AND conversation_id = $2 AND sender_id != $3 AND read_at IS NULL
		RETURNING sender_id, read_at
	`, messageID, conversationID, readerID).Scan(&senderID, &readAt)
	if err == pgx.ErrNoRows {
		// Already read or sender tried to read own message — not an error
		return "", time.Time{}, nil
	}
	return
}
