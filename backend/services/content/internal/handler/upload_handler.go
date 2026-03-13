package handler

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/google/uuid"
)

type UploadHandler struct {
	uploadDir string
	baseURL   string
}

func NewUploadHandler() *UploadHandler {
	dir := os.Getenv("UPLOAD_DIR")
	if dir == "" {
		dir = "./uploads"
	}
	base := os.Getenv("UPLOAD_BASE_URL")
	if base == "" {
		base = "/upload/files"
	}
	os.MkdirAll(dir, 0o755)
	return &UploadHandler{uploadDir: dir, baseURL: base}
}

// POST /upload/file
func (h *UploadHandler) UploadFile(c *fiber.Ctx) error {
	file, err := c.FormFile("file")
	if err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "file required"})
	}

	// Validate file size (max 10MB)
	if file.Size > 10*1024*1024 {
		return c.Status(400).JSON(fiber.Map{"error": "file too large (max 10MB)"})
	}

	// Validate extension
	ext := strings.ToLower(filepath.Ext(file.Filename))
	allowed := map[string]bool{
		".jpg": true, ".jpeg": true, ".png": true, ".gif": true,
		".webp": true, ".mp4": true, ".mov": true,
	}
	if !allowed[ext] {
		return c.Status(400).JSON(fiber.Map{"error": "unsupported file type"})
	}

	// Generate unique filename
	filename := fmt.Sprintf("%s_%d%s", uuid.New().String(), time.Now().Unix(), ext)
	savePath := filepath.Join(h.uploadDir, filename)

	if err := c.SaveFile(file, savePath); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "file save failed"})
	}

	url := h.baseURL + "/" + filename
	return c.Status(201).JSON(fiber.Map{
		"url":      url,
		"filename": filename,
		"size":     file.Size,
	})
}
