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
	"github.com/univercity/services/content/internal/handler"
)

const sprint4Migration = `
ALTER TABLE comments ADD COLUMN IF NOT EXISTS like_count INTEGER DEFAULT 0;
CREATE TABLE IF NOT EXISTS comment_likes (
	comment_id  UUID REFERENCES comments(id) ON DELETE CASCADE,
	user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
	created_at  TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (comment_id, user_id)
);
`

const sprint3Migration = `
CREATE TABLE IF NOT EXISTS stories (
	id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	author_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
	university_id UUID REFERENCES universities(id),
	media_url TEXT NOT NULL,
	type VARCHAR(20) NOT NULL DEFAULT 'image',
	view_count INTEGER DEFAULT 0,
	expires_at TIMESTAMP DEFAULT NOW() + INTERVAL '24 hours',
	created_at TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS story_views (
	story_id UUID REFERENCES stories(id) ON DELETE CASCADE,
	user_id UUID REFERENCES users(id) ON DELETE CASCADE,
	created_at TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (story_id, user_id)
);
`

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
	// Apply sprint 3 schema (idempotent)
	if _, err := db.Exec(ctx, sprint3Migration); err != nil {
		log.Printf("WARNING: sprint3 migration: %v", err)
	}
	// Apply sprint 4 schema (idempotent)
	if _, err := db.Exec(ctx, sprint4Migration); err != nil {
		log.Printf("WARNING: sprint4 migration: %v", err)
	}

	app := fiber.New(fiber.Config{AppName: "UniApp Content Service"})
	app.Use(cors.New())
	app.Use(logger.New())

	h := handler.New(db)
	sh := handler.NewStoryHandler(db)
	ch := handler.NewCommentHandler(db)

	content := app.Group("/content")

	// Public feed (optional auth for like/save status)
	content.Use(handler.OptionalAuth)
	content.Get("/posts/feed", h.GetFeed)
	content.Get("/posts/user/:user_id", h.GetUserPosts)
	content.Get("/posts/:id", h.GetPost)
	content.Get("/posts/:id/comments", ch.GetComments)
	content.Get("/stories", sh.GetActiveStories)
	content.Get("/stories/:id", sh.GetStory)

	// Protected routes
	protected := content.Group("", handler.AuthMiddleware)
	protected.Post("/posts", h.CreatePost)
	protected.Post("/posts/:id/like", h.LikePost)
	protected.Post("/posts/:id/save", h.SavePost)
	protected.Post("/posts/:id/comments", ch.CreateComment)
	protected.Post("/posts/:id/comments/:cid/like", ch.LikeComment)
	protected.Delete("/posts/:id/comments/:cid", ch.DeleteComment)
	protected.Post("/stories", sh.CreateStory)
	protected.Post("/stories/:id/view", sh.ViewStory)

	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok", "service": "content"})
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8003"
	}
	log.Printf("Content service starting on :%s", port)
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
