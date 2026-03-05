package domain

type User struct {
	ID               string  `json:"id"`
	Email            string  `json:"email"`
	UniEmail         *string `json:"uni_email,omitempty"`
	UniEmailVerified bool    `json:"uni_email_verified"`
	Username         string  `json:"username"`
	DisplayName      string  `json:"display_name"`
	Bio              *string `json:"bio,omitempty"`
	AvatarURL        *string `json:"avatar_url,omitempty"`
	UniversityID     *string `json:"university_id,omitempty"`
	UniversityName   *string `json:"university_name,omitempty"`
	UniversityDomain *string `json:"university_domain,omitempty"`
	Role             string  `json:"role"`
	Followers        int     `json:"followers"`
	Following        int     `json:"following"`
	Posts            int     `json:"posts"`
}
