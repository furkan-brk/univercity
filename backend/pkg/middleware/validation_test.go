package middleware

import "testing"

func TestValidUUID(t *testing.T) {
	tests := []struct {
		name  string
		input string
		want  bool
	}{
		{"valid lowercase", "550e8400-e29b-41d4-a716-446655440000", true},
		{"valid uppercase", "550E8400-E29B-41D4-A716-446655440000", true},
		{"valid mixed case", "550e8400-E29B-41d4-a716-446655440000", true},
		{"empty string", "", false},
		{"too short", "550e8400", false},
		{"no dashes", "550e8400e29b41d4a716446655440000", false},
		{"wrong dash positions", "550e-8400e29b-41d4a716-446655440000", false},
		{"contains non-hex char", "550e8400-e29b-41d4-g716-446655440000", false},
		{"extra characters", "550e8400-e29b-41d4-a716-4466554400001", false},
		{"with braces", "{550e8400-e29b-41d4-a716-446655440000}", false},
		{"plain word", "not-a-uuid", false},
		{"just dashes", "----", false},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := ValidUUID(tt.input)
			if got != tt.want {
				t.Errorf("ValidUUID(%q) = %v, want %v", tt.input, got, tt.want)
			}
		})
	}
}
