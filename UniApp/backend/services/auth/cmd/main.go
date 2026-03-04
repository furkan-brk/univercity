package main

import (
	"log"
	"os"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/univercity/services/auth/internal/handler"
)

func main() {
	app := fiber.New(fiber.Config{
		AppName: "UniApp Auth Service",
	})

	app.Use(cors.New())
	app.Use(logger.New())

	h := handler.New()

	auth := app.Group("/auth")
	auth.Post("/send-otp", h.SendOTP)
	auth.Post("/verify-otp", h.VerifyOTP)
	auth.Post("/link-university", h.LinkUniversityEmail)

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
