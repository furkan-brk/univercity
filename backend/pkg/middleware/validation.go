package middleware

import "regexp"

var uuidRegex = regexp.MustCompile(`^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$`)

// ValidUUID checks if a string is a valid UUID format.
func ValidUUID(id string) bool {
	return uuidRegex.MatchString(id)
}
