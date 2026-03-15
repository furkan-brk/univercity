package hub

import (
	"encoding/json"
	"log"
	"time"

	"github.com/gofiber/websocket/v2"
)

const (
	writeWait  = 10 * time.Second
	pongWait   = 60 * time.Second
	pingPeriod = 30 * time.Second
	maxMsgSize = 4096
)

// IncomingMessage represents a message received from a WebSocket client.
type IncomingMessage struct {
	Type           string `json:"type"`            // "typing", "read", "ping"
	ConversationID string `json:"conversation_id"` // required for typing/read
	MessageID      string `json:"message_id"`      // required for read receipts
}

// MessageHandler is a callback invoked by the client when it receives
// a typed message from the WebSocket connection.
type MessageHandler func(userID string, msg IncomingMessage)

type Client struct {
	UserID    string
	hub       *Hub
	conn      *websocket.Conn
	send      chan []byte
	onMessage MessageHandler
}

func NewClient(userID string, hub *Hub, conn *websocket.Conn) *Client {
	return &Client{
		UserID: userID,
		hub:    hub,
		conn:   conn,
		send:   make(chan []byte, 32),
	}
}

// SetMessageHandler sets the handler for incoming client messages.
func (c *Client) SetMessageHandler(h MessageHandler) {
	c.onMessage = h
}

// ReadPump reads from WS and dispatches typed messages to the handler.
func (c *Client) ReadPump() {
	defer func() {
		c.hub.Unregister(c)
		c.conn.Close()
	}()
	c.conn.SetReadLimit(maxMsgSize)
	c.conn.SetReadDeadline(time.Now().Add(pongWait))
	c.conn.SetPongHandler(func(string) error {
		c.conn.SetReadDeadline(time.Now().Add(pongWait))
		return nil
	})
	for {
		_, data, err := c.conn.ReadMessage()
		if err != nil {
			break
		}

		// Try to parse as a typed message
		var msg IncomingMessage
		if err := json.Unmarshal(data, &msg); err != nil {
			continue // ignore malformed messages
		}

		// Handle client-side pong/ping as application-level keepalive
		if msg.Type == "ping" {
			pong, _ := json.Marshal(map[string]string{"event": "pong"})
			select {
			case c.send <- pong:
			default:
			}
			continue
		}

		// Dispatch to handler
		if c.onMessage != nil && msg.Type != "" {
			c.onMessage(c.UserID, msg)
		}
	}
}

// WritePump writes queued messages to the client and sends periodic pings.
func (c *Client) WritePump() {
	ticker := time.NewTicker(pingPeriod)
	defer func() {
		ticker.Stop()
		c.conn.Close()
	}()
	for {
		select {
		case message, ok := <-c.send:
			c.conn.SetWriteDeadline(time.Now().Add(writeWait))
			if !ok {
				c.conn.WriteMessage(websocket.CloseMessage, []byte{})
				return
			}
			if err := c.conn.WriteMessage(websocket.TextMessage, message); err != nil {
				log.Printf("ws write error: %v", err)
				return
			}

		case <-ticker.C:
			c.conn.SetWriteDeadline(time.Now().Add(writeWait))
			if err := c.conn.WriteMessage(websocket.PingMessage, nil); err != nil {
				return
			}
		}
	}
}
