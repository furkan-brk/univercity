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

// Tables are managed by database migrations — no auto-migration here.
// clubs: id, name, description, university_id, owner_id, category, logo_url,
//        is_org_admin, is_verified, member_count, created_at
// club_members: club_id, user_id, role, joined_at

func main() {
	ctx := context.Background()

	db, err := connectPostgres(ctx)
	if err != nil {
		log.Fatalf("postgres: %v", err)
	}
	defer db.Close()

	// Tables managed by migrations — verify connectivity
	log.Println("Database connected, tables expected from migrations")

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
