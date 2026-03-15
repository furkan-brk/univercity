package main

import (
	"context"
	"fmt"
	"log"
	"os"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	fws "github.com/gofiber/websocket/v2"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/chat/internal/handler"
	"github.com/univercity/services/chat/internal/hub"
)

const chatMigration = `
CREATE TABLE IF NOT EXISTS conversations (
	id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	created_at TIMESTAMP DEFAULT NOW(),
	updated_at TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS conversation_participants (
	conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
	user_id UUID REFERENCES users(id) ON DELETE CASCADE,
	PRIMARY KEY (conversation_id, user_id)
);
CREATE TABLE IF NOT EXISTS messages (
	id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE NOT NULL,
	sender_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
	content TEXT NOT NULL,
	type VARCHAR(20) DEFAULT 'text',
	read_at TIMESTAMP,
	created_at TIMESTAMP DEFAULT NOW()
);
`

func main() {
	ctx := context.Background()

	db, err := connectPostgres(ctx)
	if err != nil {
		log.Fatalf("postgres: %v", err)
	}
	defer db.Close()

	if _, err := db.Exec(ctx, chatMigration); err != nil {
		log.Printf("WARNING: chat migration: %v", err)
	}

	wsHub := hub.New()
	go wsHub.Run()

	app := fiber.New(fiber.Config{AppName: "UniApp Chat Service"})
	app.Use(cors.New(cors.Config{
		AllowOrigins: "*",
		AllowMethods: "GET,POST,PUT,DELETE,OPTIONS",
		AllowHeaders: "Origin,Content-Type,Accept,Authorization",
	}))
	app.Use(logger.New())

	h := handler.New(db, wsHub)

	chat := app.Group("/chat")

	// WebSocket endpoint — auth via query param token
	chat.Use("/ws", func(c *fiber.Ctx) error {
		if fws.IsWebSocketUpgrade(c) {
			return handler.WSAuthMiddleware(c)
		}
		return fiber.ErrUpgradeRequired
	})
	chat.Get("/ws", handler.ServeWS(wsHub, h))

	// REST endpoints
	protected := chat.Group("", handler.AuthMiddleware)
	protected.Get("/conversations", h.GetConversations)
	protected.Post("/conversations", h.GetOrCreateConversation)
	protected.Get("/conversations/:id/messages", h.GetMessages)
	protected.Post("/conversations/:id/messages", h.SendMessage)
	protected.Get("/online/:user_id", h.GetOnlineStatus)

	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok", "service": "chat"})
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8004"
	}
	log.Printf("Chat service starting on :%s", port)
	log.Fatal(app.Listen(":" + port))
}

func connectPostgres(ctx context.Context) (*pgxpool.Pool, error) {
	getenv := func(key, fallback string) string {
		if v := os.Getenv(key); v != "" {
			return v
		}
		return fallback
	}
	dsn := fmt.Sprintf(
		"host=%s port=%s user=%s password=%s dbname=%s sslmode=disable",
		getenv("PG_HOST", "localhost"),
		getenv("PG_PORT", "5432"),
		getenv("PG_USER", "univercity"),
		getenv("PG_PASSWORD", "univercity"),
		getenv("PG_DB", "univercity"),
	)
	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		return nil, err
	}
	if err := pool.Ping(ctx); err != nil {
		return nil, err
	}
	return pool, nil
}
