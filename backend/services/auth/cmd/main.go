package main

import (
	"context"
	"log"
	"os"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
	"github.com/univercity/services/auth/internal/handler"
)

func main() {
	ctx := context.Background()

	// PostgreSQL
	db, err := connectPostgres(ctx)
	if err != nil {
		log.Fatalf("postgres: %v", err)
	}
	defer db.Close()

	// Redis
	rdb, err := connectRedis(ctx)
	if err != nil {
		log.Fatalf("redis: %v", err)
	}
	defer rdb.Close()

	app := fiber.New(fiber.Config{
		AppName: "UniApp Auth Service",
	})
	app.Use(cors.New())
	app.Use(logger.New())

	h := handler.New(db, rdb)

	auth := app.Group("/auth")
	auth.Post("/send-otp", h.SendOTP)
	auth.Post("/verify-otp", h.VerifyOTP)
	auth.Post("/link-university", h.LinkUniversityEmail)
	auth.Post("/refresh", h.RefreshToken)
	auth.Post("/verify-university-otp", h.VerifyUniversityOTP)

	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok", "service": "auth"})
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8001"
	}
	log.Printf("Auth service starting on :%s", port)
	log.Fatal(app.Listen(":" + port))
}

func connectPostgres(ctx context.Context) (*pgxpool.Pool, error) {
	getenv := func(key, fallback string) string {
		if v := os.Getenv(key); v != "" {
			return v
		}
		return fallback
	}
	dsn := "host=" + getenv("PG_HOST", "localhost") +
		" port=" + getenv("PG_PORT", "5432") +
		" user=" + getenv("PG_USER", "univercity") +
		" password=" + getenv("PG_PASSWORD", "univercity") +
		" dbname=" + getenv("PG_DB", "univercity") +
		" sslmode=disable"

	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		return nil, err
	}
	if err := pool.Ping(ctx); err != nil {
		return nil, err
	}
	return pool, nil
}

func connectRedis(ctx context.Context) (*redis.Client, error) {
	getenv := func(key, fallback string) string {
		if v := os.Getenv(key); v != "" {
			return v
		}
		return fallback
	}
	rdb := redis.NewClient(&redis.Options{
		Addr:     getenv("REDIS_HOST", "localhost") + ":" + getenv("REDIS_PORT", "6379"),
		Password: getenv("REDIS_PASSWORD", ""),
		DB:       0,
	})
	if err := rdb.Ping(ctx).Err(); err != nil {
		return nil, err
	}
	return rdb, nil
}
