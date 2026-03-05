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
	"github.com/univercity/services/club/internal/handler"
)

const sprint3Migration = `
CREATE TABLE IF NOT EXISTS clubs (
	id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	name VARCHAR(100) NOT NULL,
	description TEXT,
	university_id UUID REFERENCES universities(id) NOT NULL,
	creator_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
	avatar_url TEXT,
	member_count INTEGER DEFAULT 0,
	created_at TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS club_members (
	club_id UUID REFERENCES clubs(id) ON DELETE CASCADE,
	user_id UUID REFERENCES users(id) ON DELETE CASCADE,
	role VARCHAR(20) DEFAULT 'member',
	joined_at TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (club_id, user_id)
);
`

func main() {
	ctx := context.Background()

	db, err := connectPostgres(ctx)
	if err != nil {
		log.Fatalf("postgres: %v", err)
	}
	defer db.Close()

	// Apply sprint 3 schema (idempotent)
	if _, err := db.Exec(ctx, sprint3Migration); err != nil {
		log.Printf("WARNING: sprint3 migration: %v", err)
	}

	app := fiber.New(fiber.Config{AppName: "UniApp Club Service"})
	app.Use(cors.New())
	app.Use(logger.New())

	h := handler.New(db)

	club := app.Group("/club")

	// Public routes (optional auth for membership status)
	club.Use(handler.OptionalAuth)
	club.Get("/clubs", h.ListClubs)
	club.Get("/clubs/:id", h.GetClub)
	club.Get("/clubs/:id/members", h.GetMembers)

	// Protected routes
	protected := club.Group("", handler.AuthMiddleware)
	protected.Post("/clubs", h.CreateClub)
	protected.Post("/clubs/:id/join", h.JoinClub)
	protected.Delete("/clubs/:id/join", h.LeaveClub)

	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok", "service": "club"})
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8005"
	}
	log.Printf("Club service starting on :%s", port)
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
