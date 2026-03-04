package domain

import "../../../../../UniApp/backend/services/auth/internal/domain/strings"

// UniversityFromEmail parses the edu.tr domain from an email address
// and returns the university short name. Returns empty string if not an edu.tr email.
func UniversityDomainFromEmail(email string) (string, bool) {
	parts := strings.Split(strings.ToLower(email), "@")
	if len(parts) != 2 {
		return "", false
	}
	domain := parts[1]
	if !strings.HasSuffix(domain, ".edu.tr") {
		return "", false
	}
	return domain, true
}

// IsEduTR checks if email belongs to any Turkish university.
func IsEduTR(email string) bool {
	_, ok := UniversityDomainFromEmail(email)
	return ok
}

// IsGmail checks if the email is a Gmail address.
func IsGmail(email string) bool {
	return strings.HasSuffix(strings.ToLower(email), "@gmail.com")
}
