package middleware

import (
	"strconv"
	"strings"

	"github.com/gofiber/fiber/v2"
	jwtpkg "github.com/univercity/pkg/jwt"
)

// AuthMiddleware validates Bearer JWT and stores user claims in context locals.
func AuthMiddleware(c *fiber.Ctx) error {
	auth := c.Get("Authorization")
	tokenStr, ok := strings.CutPrefix(auth, "Bearer ")
	if !ok {
		return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
	}

	claims, err := jwtpkg.Validate(tokenStr)
	if err != nil {
		return c.Status(401).JSON(fiber.Map{"error": "invalid token"})
	}

	c.Locals("user_id", claims.UserID)
	c.Locals("university_id", claims.UniversityID)
	c.Locals("username", claims.Username)
	c.Locals("role", claims.Role)
	return c.Next()
}

// OptionalAuth parses JWT if present but doesn't require it.
func OptionalAuth(c *fiber.Ctx) error {
	auth := c.Get("Authorization")
	if tokenStr, ok := strings.CutPrefix(auth, "Bearer "); ok {
		claims, err := jwtpkg.Validate(tokenStr)
		if err == nil {
			c.Locals("user_id", claims.UserID)
			c.Locals("university_id", claims.UniversityID)
			c.Locals("username", claims.Username)
			c.Locals("role", claims.Role)
		}
	}
	return c.Next()
}

// CurrentUserID extracts user_id from fiber context locals.
func CurrentUserID(c *fiber.Ctx) string {
	if v, ok := c.Locals("user_id").(string); ok {
		return v
	}
	return ""
}

// CurrentUniversityID extracts university_id from fiber context locals.
func CurrentUniversityID(c *fiber.Ctx) string {
	if v, ok := c.Locals("university_id").(string); ok {
		return v
	}
	return ""
}

// CurrentUsername extracts username from fiber context locals.
func CurrentUsername(c *fiber.Ctx) string {
	if v, ok := c.Locals("username").(string); ok {
		return v
	}
	return ""
}

// PaginationParams extracts limit and offset from query params.
func PaginationParams(c *fiber.Ctx) (limit, offset int) {
	limit, _ = strconv.Atoi(c.Query("limit", "20"))
	offset, _ = strconv.Atoi(c.Query("offset", "0"))
	if limit <= 0 || limit > 50 {
		limit = 20
	}
	return
}
