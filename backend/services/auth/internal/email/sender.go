package email

import (
	"fmt"
	"net/smtp"
	"os"
)

type Sender struct {
	host     string
	port     string
	from     string
	password string
}

func NewSender() *Sender {
	getenv := func(key, fallback string) string {
		if v := os.Getenv(key); v != "" {
			return v
		}
		return fallback
	}
	return &Sender{
		host:     getenv("SMTP_HOST", "smtp.gmail.com"),
		port:     getenv("SMTP_PORT", "587"),
		from:     getenv("SMTP_FROM", ""),
		password: getenv("SMTP_PASSWORD", ""),
	}
}

func (s *Sender) IsConfigured() bool {
	return s.from != "" && s.password != ""
}

func (s *Sender) SendOTP(to, otp string) error {
	if !s.IsConfigured() {
		fmt.Printf("[DEV] OTP for %s: %s (SMTP not configured)\n", to, otp)
		return nil
	}

	subject := "UniApp Doğrulama Kodu"
	body := fmt.Sprintf(`Merhaba,

UniApp doğrulama kodunuz: %s

Bu kod 5 dakika içinde geçerliliğini yitirecektir.

İyi günler,
UniApp Ekibi`, otp)

	msg := fmt.Sprintf("From: UniApp <%s>\r\nTo: %s\r\nSubject: %s\r\nMIME-Version: 1.0\r\nContent-Type: text/plain; charset=\"UTF-8\"\r\n\r\n%s",
		s.from, to, subject, body)

	auth := smtp.PlainAuth("", s.from, s.password, s.host)
	addr := s.host + ":" + s.port

	if err := smtp.SendMail(addr, auth, s.from, []string{to}, []byte(msg)); err != nil {
		fmt.Printf("[EMAIL] Failed to send to %s: %v\n", to, err)
		return fmt.Errorf("email gönderilemedi: %w", err)
	}

	fmt.Printf("[EMAIL] OTP sent to %s\n", to)
	return nil
}
