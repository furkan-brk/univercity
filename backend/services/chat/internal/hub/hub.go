package hub

import (
	"encoding/json"
	"log"
	"sync"
)

// Hub maintains the set of active WebSocket clients
type Hub struct {
	clients    map[string]*Client // userID -> client
	register   chan *Client
	unregister chan *Client
	broadcast  chan *Message
	mu         sync.RWMutex
}

type Message struct {
	SenderID       string
	ConversationID string
	Payload        []byte
}

func New() *Hub {
	return &Hub{
		clients:    make(map[string]*Client),
		register:   make(chan *Client, 16),
		unregister: make(chan *Client, 16),
		broadcast:  make(chan *Message, 256),
	}
}

func (h *Hub) Run() {
	for {
		select {
		case client := <-h.register:
			h.mu.Lock()
			h.clients[client.UserID] = client
			h.mu.Unlock()
			log.Printf("hub: user %s connected", client.UserID)

		case client := <-h.unregister:
			h.mu.Lock()
			if existing, ok := h.clients[client.UserID]; ok && existing == client {
				delete(h.clients, client.UserID)
				close(client.send)
			}
			h.mu.Unlock()
			log.Printf("hub: user %s disconnected", client.UserID)

		case msg := <-h.broadcast:
			h.mu.RLock()
			if target, ok := h.clients[msg.SenderID]; ok {
				select {
				case target.send <- msg.Payload:
				default:
					// slow client — disconnect
				}
			}
			h.mu.RUnlock()
		}
	}
}

func (h *Hub) Register(c *Client)   { h.register <- c }
func (h *Hub) Unregister(c *Client) { h.unregister <- c }

// SendToUser pushes a JSON payload to a connected user.
func (h *Hub) SendToUser(userID string, event string, data any) {
	type wsMsg struct {
		Event string `json:"event"`
		Data  any    `json:"data"`
	}
	payload, err := json.Marshal(wsMsg{Event: event, Data: data})
	if err != nil {
		return
	}
	h.mu.RLock()
	client, ok := h.clients[userID]
	h.mu.RUnlock()
	if ok {
		select {
		case client.send <- payload:
		default:
		}
	}
}

// SendRawToUser pushes a pre-serialized JSON payload to a connected user.
func (h *Hub) SendRawToUser(userID string, payload []byte) {
	h.mu.RLock()
	client, ok := h.clients[userID]
	h.mu.RUnlock()
	if ok {
		select {
		case client.send <- payload:
		default:
		}
	}
}

// IsOnline returns true if a user has an active WebSocket connection.
func (h *Hub) IsOnline(userID string) bool {
	h.mu.RLock()
	_, ok := h.clients[userID]
	h.mu.RUnlock()
	return ok
}

// GetOnlineUserIDs returns a list of user IDs that are currently connected.
func (h *Hub) GetOnlineUserIDs() []string {
	h.mu.RLock()
	defer h.mu.RUnlock()
	ids := make([]string, 0, len(h.clients))
	for id := range h.clients {
		ids = append(ids, id)
	}
	return ids
}
