package main

import (
	"log"
	"os"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/gofiber/fiber/v2/middleware/proxy"
)

var serviceMap = map[string]string{
	"auth":         "http://auth-service:8001",
	"user":         "http://user-service:8002",
	"content":      "http://content-service:8003",
	"chat":         "http://chat-service:8004",
	"club":         "http://club-service:8005",
	"event":        "http://event-service:8006",
	"activity":     "http://user-service:8002",
	"gamification": "http://user-service:8002",
	"upload":       "http://content-service:8003",
}

func main() {
	app := fiber.New(fiber.Config{
		AppName: "UniApp API Gateway",
	})

	app.Use(cors.New(cors.Config{
		AllowOrigins: "*",
		AllowMethods: "GET,POST,PUT,DELETE,PATCH,OPTIONS",
		AllowHeaders: "Origin,Content-Type,Accept,Authorization",
	}))
	app.Use(logger.New())

	// Health
	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok", "service": "gateway"})
	})

	// Route: /api/v1/{service}/{path}
	app.All("/api/v1/:service/*", func(c *fiber.Ctx) error {
		svc := c.Params("service")
		upstream, ok := serviceMap[svc]
		if !ok {
			return c.Status(404).JSON(fiber.Map{"error": "service not found"})
		}
		target := upstream + "/" + svc + "/" + c.Params("*")
		if qs := string(c.Request().URI().QueryString()); qs != "" {
			target += "?" + qs
		}
		return proxy.Do(c, target)
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8000"
	}

	log.Printf("API Gateway starting on :%s", port)
	log.Fatal(app.Listen(":" + port))
}
