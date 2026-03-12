package handler

import (
	"context"
	"crypto/rand"
	"fmt"
	"math/big"
	"os"
	"strings"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/golang-jwt/jwt/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
	"github.com/univercity/services/auth/internal/domain"
	"github.com/univercity/services/auth/internal/email"
	"github.com/univercity/services/auth/internal/repository"
)

type AuthHandler struct {
	userRepo *repository.UserRepo
	rdb      *redis.Client
	mailer   *email.Sender
}

func New(db *pgxpool.Pool, rdb *redis.Client) *AuthHandler {
	return &AuthHandler{
		userRepo: repository.NewUserRepo(db),
		rdb:      rdb,
		mailer:   email.NewSender(),
	}
}

// ─── OTP helpers ─────────────────────────────────────────────────────────────

func otpKey(email string) string { return "otp:" + email }

func (h *AuthHandler) storeOTP(ctx context.Context, email, code string) error {
	return h.rdb.Set(ctx, otpKey(email), code, 5*time.Minute).Err()
}

func (h *AuthHandler) verifyAndDeleteOTP(ctx context.Context, email, code string) (bool, error) {
	stored, err := h.rdb.Get(ctx, otpKey(email)).Result()
	if err != nil {
		return false, nil // key missing or expired
	}
	if stored != strings.TrimSpace(code) {
		return false, nil
	}
	h.rdb.Del(ctx, otpKey(email))
	return true, nil
}

// ─── JWT ─────────────────────────────────────────────────────────────────────

type jwtClaims struct {
	UserID       string `json:"user_id"`
	UniversityID string `json:"university_id"`
	Role         string `json:"role"`
	Username     string `json:"username"`
	jwt.RegisteredClaims
}

func jwtSecret() []byte {
	s := os.Getenv("JWT_SECRET")
	if s == "" {
		s = "changeme-in-production"
	}
	return []byte(s)
}

func generateTokens(userID, universityID, role, username string) (access, refresh string, err error) {
	accessToken := jwt.NewWithClaims(jwt.SigningMethodHS256, jwtClaims{
		UserID:       userID,
		UniversityID: universityID,
		Role:         role,
		Username:     username,
		RegisteredClaims: jwt.RegisteredClaims{
			ExpiresAt: jwt.NewNumericDate(time.Now().Add(15 * time.Minute)),
			IssuedAt:  jwt.NewNumericDate(time.Now()),
		},
	})
	access, err = accessToken.SignedString(jwtSecret())
	if err != nil {
		return
	}

	refreshToken := jwt.NewWithClaims(jwt.SigningMethodHS256, jwt.RegisteredClaims{
		Subject:   userID,
		ExpiresAt: jwt.NewNumericDate(time.Now().Add(30 * 24 * time.Hour)),
		IssuedAt:  jwt.NewNumericDate(time.Now()),
	})
	refresh, err = refreshToken.SignedString(jwtSecret())
	return
}

// ─── Handlers ────────────────────────────────────────────────────────────────

// POST /auth/send-otp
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

	isEdu := domain.IsEduTR(email)
	isGmail := domain.IsGmail(email)
	if !isEdu && !isGmail {
		return c.Status(400).JSON(fiber.Map{
			"error": "Lütfen üniversite mailinizi (.edu.tr) veya Gmail adresinizi kullanın",
		})
	}

	otp, err := generateOTP()
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "otp generation failed"})
	}

	if err := h.storeOTP(c.Context(), email, otp); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "otp store failed"})
	}

	if err := h.mailer.SendOTP(email, otp); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "Email gönderilemedi"})
	}

	resp := fiber.Map{
		"message":    "OTP gönderildi",
		"email_type": map[bool]string{true: "edu", false: "gmail"}[isEdu],
	}
	if isEdu {
		if d, ok := domain.UniversityDomainFromEmail(email); ok {
			resp["university_domain"] = d
		}
	}
	if c.Get("X-Dev-Mode") == "true" {
		resp["dev_otp"] = otp
	}
	return c.JSON(resp)
}

// POST /auth/verify-otp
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

	ok, err := h.verifyAndDeleteOTP(c.Context(), email, body.OTP)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "otp verification failed"})
	}
	if !ok {
		return c.Status(400).JSON(fiber.Map{"error": "Geçersiz veya süresi dolmuş OTP"})
	}

	// Resolve university
	var universityID *string
	if uniDomain, isEdu := domain.UniversityDomainFromEmail(email); isEdu {
		universityID, err = h.userRepo.GetUniversityIDByDomain(c.Context(), uniDomain)
		if err != nil {
			return c.Status(500).JSON(fiber.Map{"error": "university lookup failed"})
		}
	}

	// Upsert user in PostgreSQL
	user, err := h.userRepo.UpsertUser(c.Context(), email, body.Username, body.DisplayName, universityID)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "user creation failed: " + err.Error()})
	}

	// Generate real JWT tokens
	uniIDStr := ""
	if user.UniversityID != nil {
		uniIDStr = *user.UniversityID
	}
	access, refresh, err := generateTokens(user.ID, uniIDStr, user.Role, user.Username)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "token generation failed"})
	}

	userResp := fiber.Map{
		"id":           user.ID,
		"email":        user.Email,
		"username":     user.Username,
		"display_name": user.DisplayName,
		"role":         user.Role,
	}
	if user.UniversityID != nil {
		userResp["university_id"] = *user.UniversityID
	}
	if user.UniversityDomain != nil {
		userResp["university_domain"] = *user.UniversityDomain
	}
	if user.UniversityName != nil {
		userResp["university_name"] = *user.UniversityName
	}

	return c.JSON(fiber.Map{
		"user":          userResp,
		"access_token":  access,
		"refresh_token": refresh,
		"message":       "Giriş başarılı",
	})
}

// POST /auth/link-university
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

	otp, _ := generateOTP()
	if err := h.storeOTP(c.Context(), uniEmail, otp); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "otp store failed"})
	}

	if err := h.mailer.SendOTP(uniEmail, otp); err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "Email gönderilemedi"})
	}

	resp := fiber.Map{
		"message":           "Üniversite mailinize OTP gönderildi",
		"university_domain": universityDomain,
	}
	if c.Get("X-Dev-Mode") == "true" {
		resp["dev_otp"] = otp
	}
	return c.JSON(resp)
}

func generateOTP() (string, error) {
	max := big.NewInt(999999)
	n, err := rand.Int(rand.Reader, max)
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%06d", n.Int64()), nil
}
