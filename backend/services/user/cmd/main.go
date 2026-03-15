package main

import (
	"context"
	"fmt"
	"log"
	"os"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/univercity/services/user/internal/handler"
)

const streakMigration = `
ALTER TABLE user_points ADD COLUMN IF NOT EXISTS streak_days INTEGER DEFAULT 0;
ALTER TABLE user_points ADD COLUMN IF NOT EXISTS last_active_date DATE;
`

const badgeSeedMigration = `
INSERT INTO badges (name, description, icon_url, category, required_points)
SELECT * FROM (VALUES
	('İlk Post', 'İlk gönderini paylaştın!', '📝', 'post_count', 10),
	('Yazar', '5 gönderi paylaştın', '✍️', 'post_count', 50),
	('Hikaye Anlatıcı', '10 gönderi paylaştın', '📚', 'post_count', 100),
	('İlk Yorum', 'İlk yorumunu yaptın!', '💬', 'comment_count', 5),
	('Sohbetçi', '10 yorum yaptın', '🗣️', 'comment_count', 50),
	('Blogger', 'İlk blog yazını paylaştın!', '📰', 'post_count', 20),
	('Tutarlı', '3 gün üst üste aktifsin', '🔥', 'streak', 30),
	('Adanmış', '7 gün üst üste aktifsin', '💪', 'streak', 70),
	('Popüler', '300 puana ulaştın', '🌟', 'level', 300),
	('Süper Star', '750 puana ulaştın', '💎', 'level', 750)
) AS v(name, description, icon_url, category, required_points)
WHERE NOT EXISTS (
	SELECT 1 FROM badges WHERE name = 'İlk Post'
);
`

const sprint4Migration = `
CREATE TABLE IF NOT EXISTS user_points (
	user_id      UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
	total_points INTEGER DEFAULT 0,
	updated_at   TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS badges (
	id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	name            VARCHAR(100) NOT NULL,
	description     TEXT,
	icon_url        TEXT DEFAULT '',
	category        VARCHAR(50) DEFAULT 'general',
	required_points INTEGER DEFAULT 0,
	created_at      TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS user_badges (
	user_id    UUID REFERENCES users(id) ON DELETE CASCADE,
	badge_id   UUID REFERENCES badges(id) ON DELETE CASCADE,
	earned_at  TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (user_id, badge_id)
);
INSERT INTO badges (name, description, icon_url, category, required_points)
SELECT * FROM (VALUES
	('Başlangıç', 'İlk adımını attın!', '🌱', 'level', 0),
	('Gelişen', '50 puana ulaştın', '🌿', 'level', 50),
	('Deneyimli', '200 puana ulaştın', '🌳', 'level', 200),
	('Uzman', '500 puana ulaştın', '⭐', 'level', 500),
	('Efsane', '1000 puana ulaştın', '👑', 'level', 1000)
) AS v(name, description, icon_url, category, required_points)
WHERE NOT EXISTS (SELECT 1 FROM badges LIMIT 1);
`

const sprintBMigration = `
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    type VARCHAR(20) NOT NULL,
    actor_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    target_id UUID,
    target_preview TEXT,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_type ON notifications(user_id, type);
ALTER TABLE follows ADD COLUMN IF NOT EXISTS created_at TIMESTAMP DEFAULT NOW();
`

const fcmTokenMigration = `
CREATE TABLE IF NOT EXISTS fcm_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token TEXT NOT NULL UNIQUE,
    device_type VARCHAR(20) DEFAULT 'android',
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_fcm_tokens_user ON fcm_tokens(user_id);
`

const indexMigration = `
CREATE INDEX IF NOT EXISTS idx_follows_follower ON follows(follower_id);
CREATE INDEX IF NOT EXISTS idx_follows_followee ON follows(followee_id);
CREATE INDEX IF NOT EXISTS idx_follows_created ON follows(followee_id, created_at DESC);
`

// sprint2Migration ensures Sprint 2 tables exist (idempotent).
const sprint2Migration = `
CREATE TABLE IF NOT EXISTS posts (
	id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	author_id           UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
	university_id       UUID REFERENCES universities(id),
	type                VARCHAR(20) NOT NULL DEFAULT 'tweet',
	content             TEXT,
	media_urls          TEXT[] DEFAULT '{}',
	tags                TEXT[] DEFAULT '{}',
	like_count          INTEGER DEFAULT 0,
	comment_count       INTEGER DEFAULT 0,
	save_count          INTEGER DEFAULT 0,
	scope               VARCHAR(20) DEFAULT 'in_university',
	is_organic_featured BOOLEAN DEFAULT false,
	is_manual_featured  BOOLEAN DEFAULT false,
	created_at          TIMESTAMP DEFAULT NOW(),
	updated_at          TIMESTAMP DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS post_likes (
	post_id     UUID REFERENCES posts(id) ON DELETE CASCADE,
	user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
	created_at  TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (post_id, user_id)
);
CREATE TABLE IF NOT EXISTS post_saves (
	post_id     UUID REFERENCES posts(id) ON DELETE CASCADE,
	user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
	created_at  TIMESTAMP DEFAULT NOW(),
	PRIMARY KEY (post_id, user_id)
);
CREATE TABLE IF NOT EXISTS comments (
	id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	post_id     UUID REFERENCES posts(id) ON DELETE CASCADE NOT NULL,
	author_id   UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
	content     TEXT NOT NULL,
	like_count  INTEGER DEFAULT 0,
	created_at  TIMESTAMP DEFAULT NOW()
);
`

func main() {
	ctx := context.Background()

	db, err := connectPostgres(ctx)
	if err != nil {
		log.Fatalf("postgres: %v", err)
	}
	defer db.Close()

	// Apply sprint 2 schema (idempotent)
	if _, err := db.Exec(ctx, sprint2Migration); err != nil {
		log.Printf("WARNING: sprint2 migration: %v", err)
	}

	// Apply sprint 4 schema (idempotent)
	if _, err := db.Exec(ctx, sprint4Migration); err != nil {
		log.Printf("WARNING: sprint4 migration: %v", err)
	}

	// Apply streak columns migration (idempotent)
	if _, err := db.Exec(ctx, streakMigration); err != nil {
		log.Printf("WARNING: streak migration: %v", err)
	}

	// Apply sprintB schema — notifications (idempotent)
	if _, err := db.Exec(ctx, sprintBMigration); err != nil {
		log.Printf("WARNING: sprintB migration: %v", err)
	}
	// Apply database indexes (idempotent)
	if _, err := db.Exec(ctx, indexMigration); err != nil {
		log.Printf("WARNING: index migration: %v", err)
	}
	// Seed additional gamification badges (idempotent)
	if _, err := db.Exec(ctx, badgeSeedMigration); err != nil {
		log.Printf("WARNING: badge seed migration: %v", err)
	}
	// Apply FCM token table migration (idempotent)
	if _, err := db.Exec(ctx, fcmTokenMigration); err != nil {
		log.Printf("WARNING: fcm token migration: %v", err)
	}

	app := fiber.New(fiber.Config{AppName: "UniApp User Service"})
	app.Use(cors.New())
	app.Use(logger.New())

	h := handler.New(db)
	gh := handler.NewGamificationHandler(db)

	user := app.Group("/user")
	user.Get("/search", h.Search)
	user.Get("/universities", h.GetUniversities)

	protected := user.Group("", handler.AuthMiddleware)
	protected.Get("/me", h.GetMe)
	protected.Put("/me", h.UpdateMe)
	protected.Post("/:id/follow", h.Follow)
	protected.Delete("/:id/follow", h.Unfollow)
	protected.Get("/:id/follow", h.IsFollowing)

	// Gamification routes (must be before /:username wildcard)
	gamification := protected.Group("/gamification")
	gamification.Get("/points", gh.GetPoints)
	gamification.Get("/leaderboard", gh.GetLeaderboard)
	gamification.Get("/my-rank", gh.GetMyRank)
	gamification.Get("/badges", gh.GetBadges)
	gamification.Post("/add-points", gh.AddPoints)

	// FCM token management
	fh := handler.NewFCMHandler(db)
	protected.Post("/fcm-token", fh.SaveToken)
	protected.Delete("/fcm-token", fh.DeleteToken)

	// Public profile (after protected to avoid capturing /me, /search)
	user.Get("/:username", h.GetByUsername)

	// Activity / Notifications routes
	ah := handler.NewActivityHandler(db)
	activity := app.Group("/activity", handler.AuthMiddleware)
	activity.Get("/notifications", ah.GetNotifications)
	activity.Get("/stats", ah.GetStats)
	activity.Post("/notifications/:id/read", ah.MarkAsRead)

	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok", "service": "user"})
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8002"
	}
	log.Printf("User service starting on :%s", port)
	log.Fatal(app.Listen(":" + port))
}

func connectPostgres(ctx context.Context) (*pgxpool.Pool, error) {
	getenv := func(key, fallback string) string {
		if v := os.Getenv(key); v != "" {
			return v
		}
		return fallback
	}
	dsn := fmt.Sprintf(
		"host=%s port=%s user=%s password=%s dbname=%s sslmode=disable",
		getenv("PG_HOST", "localhost"),
		getenv("PG_PORT", "5432"),
		getenv("PG_USER", "univercity"),
		getenv("PG_PASSWORD", "univercity"),
		getenv("PG_DB", "univercity"),
	)
	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		return nil, err
	}
	if err := pool.Ping(ctx); err != nil {
		return nil, err
	}
	return pool, nil
}
