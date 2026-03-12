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
	"github.com/univercity/services/event/internal/handler"
)

const sprintMigration = `
CREATE TABLE IF NOT EXISTS events (
	id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	title VARCHAR(200) NOT NULL,
	description TEXT,
	university_id UUID REFERENCES universities(id) NOT NULL,
	club_id UUID REFERENCES clubs(id) ON DELETE SET NULL,
	organizer_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
	location TEXT,
	start_date TIMESTAMP NOT NULL,
	end_date TIMESTAMP,
	max_attendees INTEGER,
	attendee_count INTEGER DEFAULT 0,
	image_url TEXT,
	created_at TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS event_attendees (
	event_id UUID REFERENCES events(id) ON DELETE CASCADE,
	user_id UUID REFERENCES users(id) ON DELETE CASCADE,
	created_at TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (event_id, user_id)
);
`

func main() {
	ctx := context.Background()

	db, err := connectPostgres(ctx)
	if err != nil {
		log.Fatalf("postgres: %v", err)
	}
	defer db.Close()

	if _, err := db.Exec(ctx, sprintMigration); err != nil {
		log.Printf("WARNING: migration: %v", err)
	}

	app := fiber.New(fiber.Config{AppName: "UniApp Event Service"})
	app.Use(cors.New())
	app.Use(logger.New())

	h := handler.New(db)

	event := app.Group("/event")

	event.Use(handler.OptionalAuth)
	event.Get("/events", h.ListEvents)
	event.Get("/events/:id", h.GetEvent)
	event.Get("/events/:id/attendees", h.GetAttendees)

	protected := event.Group("", handler.AuthMiddleware)
	protected.Post("/events", h.CreateEvent)
	protected.Post("/events/:id/attend", h.AttendEvent)
	protected.Delete("/events/:id/attend", h.LeaveEvent)

	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok", "service": "event"})
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8006"
	}
	log.Printf("Event service starting on :%s", port)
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
