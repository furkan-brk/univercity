package main

import (
	"context"
	"fmt"
	"log"
	"os"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/user/internal/handler"
)

// sprint2Migration ensures Sprint 2 tables exist (idempotent).
const sprint2Migration = `
CREATE TABLE IF NOT EXISTS posts (
	id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	author_id           UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
	university_id       UUID REFERENCES universities(id),
	type                VARCHAR(20) NOT NULL DEFAULT 'tweet',
	content             TEXT,
	media_urls          TEXT[] DEFAULT '{}',
	tags                TEXT[] DEFAULT '{}',
	like_count          INTEGER DEFAULT 0,
	comment_count       INTEGER DEFAULT 0,
	save_count          INTEGER DEFAULT 0,
	scope               VARCHAR(20) DEFAULT 'in_university',
	is_organic_featured BOOLEAN DEFAULT false,
	is_manual_featured  BOOLEAN DEFAULT false,
	created_at          TIMESTAMP DEFAULT NOW(),
	updated_at          TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS post_likes (
	post_id     UUID REFERENCES posts(id) ON DELETE CASCADE,
	user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
	created_at  TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (post_id, user_id)
);
CREATE TABLE IF NOT EXISTS post_saves (
	post_id     UUID REFERENCES posts(id) ON DELETE CASCADE,
	user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
	created_at  TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (post_id, user_id)
);
CREATE TABLE IF NOT EXISTS comments (
	id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	post_id     UUID REFERENCES posts(id) ON DELETE CASCADE NOT NULL,
	author_id   UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
	content     TEXT NOT NULL,
	created_at  TIMESTAMP DEFAULT NOW()
);
`

func main() {
	ctx := context.Background()

	db, err := connectPostgres(ctx)
	if err != nil {
		log.Fatalf("postgres: %v", err)
	}
	defer db.Close()

	// Apply sprint 2 schema (idempotent)
	if _, err := db.Exec(ctx, sprint2Migration); err != nil {
		log.Printf("WARNING: sprint2 migration: %v", err)
	}

	app := fiber.New(fiber.Config{AppName: "UniApp User Service"})
	app.Use(cors.New())
	app.Use(logger.New())

	h := handler.New(db)

	user := app.Group("/user")
	user.Get("/search", h.Search)

	protected := user.Group("", handler.AuthMiddleware)
	protected.Get("/me", h.GetMe)
	protected.Put("/me", h.UpdateMe)
	protected.Post("/:id/follow", h.Follow)
	protected.Delete("/:id/follow", h.Unfollow)
	protected.Get("/:id/follow", h.IsFollowing)

	// Public profile (after protected to avoid capturing /me, /search)
	user.Get("/:username", h.GetByUsername)

	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok", "service": "user"})
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8002"
	}
	log.Printf("User service starting on :%s", port)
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
