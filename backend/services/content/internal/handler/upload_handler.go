package handler

import (
	"fmt"
	"mime/multipart"
	"net/http"
	"os"
	"path/filepath"
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/google/uuid"
	mw "github.com/univercity/pkg/middleware"
)

// Bucket configuration: allowed buckets with their max file size in bytes.
var bucketConfig = map[string]int64{
	"avatars": 5 * 1024 * 1024,   // 5 MB
	"posts":   50 * 1024 * 1024,  // 50 MB
	"stories": 100 * 1024 * 1024, // 100 MB
	"blogs":   50 * 1024 * 1024,  // 50 MB
}

// Allowed file extensions grouped by media type.
var allowedImageExts = map[string]bool{
	".jpg": true, ".jpeg": true, ".png": true, ".webp": true,
}
var allowedVideoExts = map[string]bool{
	".mp4": true, ".mov": true,
}

// Allowed MIME types for validation.
var allowedMIMETypes = map[string]bool{
	"image/jpeg": true, "image/png": true, "image/webp": true,
	"video/mp4": true, "video/quicktime": true,
}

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

	// Create bucket subdirectories
	for bucket := range bucketConfig {
		os.MkdirAll(filepath.Join(dir, bucket), 0o755)
	}

	return &UploadHandler{uploadDir: dir, baseURL: base}
}

// POST /upload/file
// Form fields: file (required), bucket (optional, defaults to "posts")
func (h *UploadHandler) UploadFile(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	if userID == "" {
		return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
	}

	file, err := c.FormFile("file")
	if err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "file required"})
	}

	bucket := strings.TrimSpace(c.FormValue("bucket", "posts"))
	maxSize, ok := bucketConfig[bucket]
	if !ok {
		return c.Status(400).JSON(fiber.Map{
			"error":           "invalid bucket",
			"allowed_buckets": []string{"avatars", "posts", "stories", "blogs"},
		})
	}

	// Validate file size based on bucket
	if file.Size > maxSize {
		return c.Status(400).JSON(fiber.Map{
			"error":    fmt.Sprintf("file too large for bucket '%s' (max %d MB)", bucket, maxSize/(1024*1024)),
			"max_size": maxSize,
		})
	}

	// Validate extension
	ext := strings.ToLower(filepath.Ext(file.Filename))
	if !allowedImageExts[ext] && !allowedVideoExts[ext] {
		return c.Status(400).JSON(fiber.Map{
			"error":            "unsupported file type",
			"allowed_types":    []string{".jpg", ".jpeg", ".png", ".webp", ".mp4", ".mov"},
		})
	}

	// Avatars must be images
	if bucket == "avatars" && !allowedImageExts[ext] {
		return c.Status(400).JSON(fiber.Map{"error": "avatars must be image files (jpg, png, webp)"})
	}

	// Validate MIME type by sniffing first 512 bytes of the file
	if err := validateMIME(file); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": err.Error()})
	}

	// Generate unique filename: {bucket}/{user_id}/{uuid}.{ext}
	filename := uuid.New().String() + ext
	userDir := filepath.Join(h.uploadDir, bucket, userID)
	os.MkdirAll(userDir, 0o755)
	savePath := filepath.Join(userDir, filename)

	if err := c.SaveFile(file, savePath); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "file save failed"})
	}

	// Build relative path for the URL
	relativePath := bucket + "/" + userID + "/" + filename
	url := h.baseURL + "/" + relativePath

	return c.Status(201).JSON(fiber.Map{
		"url":      url,
		"path":     relativePath,
		"filename": filename,
		"bucket":   bucket,
		"size":     file.Size,
	})
}

// DELETE /upload/file?path={relative_path}
// The path must start with the caller's user ID segment (ownership check).
func (h *UploadHandler) DeleteFile(c *fiber.Ctx) error {
	userID := mw.CurrentUserID(c)
	if userID == "" {
		return c.Status(401).JSON(fiber.Map{"error": "unauthorized"})
	}

	relPath := strings.TrimSpace(c.Query("path"))
	if relPath == "" {
		return c.Status(400).JSON(fiber.Map{"error": "path query parameter required"})
	}

	// Security: clean the path and prevent directory traversal
	relPath = filepath.Clean(relPath)
	if strings.Contains(relPath, "..") {
		return c.Status(400).JSON(fiber.Map{"error": "invalid path"})
	}

	// Validate ownership: path must be {bucket}/{user_id}/{filename}
	parts := strings.Split(filepath.ToSlash(relPath), "/")
	if len(parts) != 3 {
		return c.Status(400).JSON(fiber.Map{"error": "invalid path format, expected: bucket/user_id/filename"})
	}

	pathBucket := parts[0]
	pathUserID := parts[1]

	if _, ok := bucketConfig[pathBucket]; !ok {
		return c.Status(400).JSON(fiber.Map{"error": "invalid bucket in path"})
	}

	if pathUserID != userID {
		return c.Status(403).JSON(fiber.Map{"error": "forbidden: you can only delete your own files"})
	}

	fullPath := filepath.Join(h.uploadDir, relPath)
	if _, err := os.Stat(fullPath); os.IsNotExist(err) {
		return c.Status(404).JSON(fiber.Map{"error": "file not found"})
	}

	if err := os.Remove(fullPath); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "file delete failed"})
	}

	return c.JSON(fiber.Map{"message": "file deleted"})
}

// validateMIME opens the file header and sniffs the MIME type.
func validateMIME(fh *multipart.FileHeader) error {
	f, err := fh.Open()
	if err != nil {
		return fmt.Errorf("cannot read file")
	}
	defer f.Close()

	buf := make([]byte, 512)
	n, err := f.Read(buf)
	if err != nil {
		return fmt.Errorf("cannot read file content")
	}

	mime := http.DetectContentType(buf[:n])
	if !allowedMIMETypes[mime] {
		return fmt.Errorf("detected MIME type '%s' is not allowed", mime)
	}
	return nil
}
