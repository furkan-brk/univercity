package domain

import "time"

type Conversation struct {
	ID                string     `json:"id"`
	ParticipantID     string     `json:"participant_id"`
	ParticipantName   string     `json:"participant_name"`
	ParticipantAvatar *string    `json:"participant_avatar"`
	LastMessage       *string    `json:"last_message"`
	LastMessageTime   *time.Time `json:"last_message_time"`
	UnreadCount       int        `json:"unread_count"`
	IsOnline          bool       `json:"is_online"`
	UpdatedAt         time.Time  `json:"updated_at"`
}

type Message struct {
	ID             string     `json:"id"`
	ConversationID string     `json:"conversation_id"`
	SenderID       string     `json:"sender_id"`
	SenderUsername string     `json:"sender_username"`
	Content        string     `json:"content"`
	Type           string     `json:"type"`
	IsMe           bool       `json:"is_me"`
	Status         string     `json:"status"`
	ReadAt         *time.Time `json:"read_at"`
	CreatedAt      time.Time  `json:"created_at"`
}

// WSEvent is a WebSocket push message
type WSEvent struct {
	Event string `json:"event"`
	Data  any    `json:"data"`
}
