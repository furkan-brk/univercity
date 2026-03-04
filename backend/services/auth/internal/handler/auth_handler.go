package handler

import (
	"crypto/rand"
	"fmt"
	"math/big"
	"strings"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/univercity/services/auth/internal/domain"
)

// In-memory OTP store for Sprint 1 (replace with Redis in production)
var otpStore = map[string]otpEntry{}

type otpEntry struct {
	code      string
	expiresAt time.Time
	email     string
}

type AuthHandler struct{}

func New() *AuthHandler { return &AuthHandler{} }

// POST /auth/send-otp
// Body: { "email": "22soft1038@isik.edu.tr" }
func (h *AuthHandler) SendOTP(c *fiber.Ctx) error {
	var body struct {
		Email string `json:"email"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}

	email := strings.ToLower(strings.TrimSpace(body.Email))
	if email == "" {
		return c.Status(400).JSON(fiber.Map{"error": "email required"})
	}

	// Validate: must be edu.tr OR gmail (gmail users will link edu.tr later)
	isEdu := domain.IsEduTR(email)
	isGmail := domain.IsGmail(email)
	if !isEdu && !isGmail {
		return c.Status(400).JSON(fiber.Map{
			"error": "Lütfen üniversite mailinizi (.edu.tr) veya Gmail adresinizi kullanın",
		})
	}

	// If edu.tr, detect university domain
	var universityDomain string
	if isEdu {
		universityDomain, _ = domain.UniversityDomainFromEmail(email)
	}

	// Generate 6-digit OTP
	otp, err := generateOTP()
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "otp generation failed"})
	}

	// Store OTP (5 min expiry)
	otpStore[email] = otpEntry{
		code:      otp,
		expiresAt: time.Now().Add(5 * time.Minute),
		email:     email,
	}

	// TODO Sprint 2: Actually send email via SMTP
	// For Sprint 1: return OTP in response (dev mode only)
	fmt.Printf("[DEV] OTP for %s: %s\n", email, otp)

	resp := fiber.Map{
		"message":    "OTP gönderildi",
		"email_type": map[bool]string{true: "edu", false: "gmail"}[isEdu],
	}
	if isEdu {
		resp["university_domain"] = universityDomain
	}

	// DEV ONLY: expose OTP
	if c.Get("X-Dev-Mode") == "true" {
		resp["dev_otp"] = otp
	}

	return c.JSON(resp)
}

// POST /auth/verify-otp
// Body: { "email": "...", "otp": "123456", "username": "furkan", "display_name": "Furkan Berk" }
func (h *AuthHandler) VerifyOTP(c *fiber.Ctx) error {
	var body struct {
		Email       string `json:"email"`
		OTP         string `json:"otp"`
		Username    string `json:"username"`
		DisplayName string `json:"display_name"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}

	email := strings.ToLower(strings.TrimSpace(body.Email))
	entry, exists := otpStore[email]
	if !exists {
		return c.Status(400).JSON(fiber.Map{"error": "OTP bulunamadı, yeniden gönderin"})
	}
	if time.Now().After(entry.expiresAt) {
		delete(otpStore, email)
		return c.Status(400).JSON(fiber.Map{"error": "OTP süresi doldu"})
	}
	if entry.code != strings.TrimSpace(body.OTP) {
		return c.Status(400).JSON(fiber.Map{"error": "Geçersiz OTP"})
	}

	delete(otpStore, email)

	// TODO Sprint 2: Create/fetch user from PostgreSQL
	// For Sprint 1: return mock JWT
	mockUserID := "mock-user-" + body.Username
	mockUniversityID := ""
	if universityDomain, ok := domain.UniversityDomainFromEmail(email); ok {
		mockUniversityID = universityDomain
	}

	return c.JSON(fiber.Map{
		"user": fiber.Map{
			"id":              mockUserID,
			"email":           email,
			"username":        body.Username,
			"display_name":    body.DisplayName,
			"university_id":   mockUniversityID,
			"role":            "user",
		},
		"access_token":  "mock-access-token-sprint1",
		"refresh_token": "mock-refresh-token-sprint1",
		"message":       "Giriş başarılı",
	})
}

// POST /auth/link-university
// For Gmail users: link their edu.tr email after registration
// Body: { "uni_email": "22soft1038@isik.edu.tr" }
func (h *AuthHandler) LinkUniversityEmail(c *fiber.Ctx) error {
	var body struct {
		UniEmail string `json:"uni_email"`
	}
	if err := c.BodyParser(&body); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "invalid body"})
	}

	uniEmail := strings.ToLower(strings.TrimSpace(body.UniEmail))
	if !domain.IsEduTR(uniEmail) {
		return c.Status(400).JSON(fiber.Map{"error": "Geçerli bir .edu.tr adresi giriniz"})
	}

	universityDomain, _ := domain.UniversityDomainFromEmail(uniEmail)

	// Generate and store OTP for university email
	otp, _ := generateOTP()
	otpStore[uniEmail] = otpEntry{
		code:      otp,
		expiresAt: time.Now().Add(5 * time.Minute),
		email:     uniEmail,
	}

	fmt.Printf("[DEV] University link OTP for %s: %s\n", uniEmail, otp)

	return c.JSON(fiber.Map{
		"message":           "Üniversite mailinize OTP gönderildi",
		"university_domain": universityDomain,
	})
}

func generateOTP() (string, error) {
	max := big.NewInt(999999)
	n, err := rand.Int(rand.Reader, max)
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%06d", n.Int64()), nil
}
