package jwt

import (
	"errors"
	"log"
	"os"
	"time"

	"github.com/golang-jwt/jwt/v5"
)

type Claims struct {
	UserID       string `json:"user_id"`
	UniversityID string `json:"university_id"`
	Role         string `json:"role"` // user|verified|org_admin|super_admin
	Username     string `json:"username"`
	jwt.RegisteredClaims
}

var ErrInvalidToken = errors.New("invalid token")
var ErrExpiredToken = errors.New("token expired")

func Secret() []byte {
	s := os.Getenv("JWT_SECRET")
	if s == "" {
		log.Println("WARNING: JWT_SECRET environment variable not set! Using insecure default. Set JWT_SECRET in production!")
		s = "change-this-in-production"
	}
	return []byte(s)
}

func Generate(userID, universityID, role, username string) (string, string, error) {
	// Access token: 15m
	access := jwt.NewWithClaims(jwt.SigningMethodHS256, Claims{
		UserID:       userID,
		UniversityID: universityID,
		Role:         role,
		Username:     username,
		RegisteredClaims: jwt.RegisteredClaims{
			ExpiresAt: jwt.NewNumericDate(time.Now().Add(15 * time.Minute)),
			IssuedAt:  jwt.NewNumericDate(time.Now()),
		},
	})
	accessStr, err := access.SignedString(Secret())
	if err != nil {
		return "", "", err
	}

	// Refresh token: 30d
	refresh := jwt.NewWithClaims(jwt.SigningMethodHS256, jwt.RegisteredClaims{
		Subject:   userID,
		ExpiresAt: jwt.NewNumericDate(time.Now().Add(30 * 24 * time.Hour)),
		IssuedAt:  jwt.NewNumericDate(time.Now()),
	})
	refreshStr, err := refresh.SignedString(Secret())
	if err != nil {
		return "", "", err
	}

	return accessStr, refreshStr, nil
}

func Validate(tokenStr string) (*Claims, error) {
	token, err := jwt.ParseWithClaims(tokenStr, &Claims{}, func(t *jwt.Token) (interface{}, error) {
		if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, ErrInvalidToken
		}
		return Secret(), nil
	})
	if err != nil {
		if errors.Is(err, jwt.ErrTokenExpired) {
			return nil, ErrExpiredToken
		}
		return nil, ErrInvalidToken
	}

	claims, ok := token.Claims.(*Claims)
	if !ok || !token.Valid {
		return nil, ErrInvalidToken
	}
	return claims, nil
}
