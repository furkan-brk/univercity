-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- Universities
-- ============================================================
CREATE TABLE IF NOT EXISTS universities (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name         VARCHAR(200) NOT NULL,
    short_name   VARCHAR(20),
    domain       VARCHAR(100) UNIQUE NOT NULL,  -- e.g. isik.edu.tr
    city         VARCHAR(100),
    logo_url     TEXT,
    is_verified  BOOLEAN DEFAULT false,
    created_at   TIMESTAMP DEFAULT NOW()
);

-- Seed: known Turkish universities
INSERT INTO universities (name, short_name, domain, city, is_verified) VALUES
    ('Işık Üniversitesi', 'IŞIK', 'isik.edu.tr', 'İstanbul', true),
    ('Yıldız Teknik Üniversitesi', 'YTÜ', 'yildiz.edu.tr', 'İstanbul', true),
    ('İstanbul Teknik Üniversitesi', 'İTÜ', 'itu.edu.tr', 'İstanbul', true),
    ('Boğaziçi Üniversitesi', 'BÜ', 'boun.edu.tr', 'İstanbul', true),
    ('Orta Doğu Teknik Üniversitesi', 'ODTÜ', 'metu.edu.tr', 'Ankara', true),
    ('Hacettepe Üniversitesi', 'HÜ', 'hacettepe.edu.tr', 'Ankara', true),
    ('Ankara Üniversitesi', 'AÜ', 'ankara.edu.tr', 'Ankara', true),
    ('Ege Üniversitesi', 'EÜ', 'ege.edu.tr', 'İzmir', true),
    ('Dokuz Eylül Üniversitesi', 'DEÜ', 'deu.edu.tr', 'İzmir', true),
    ('Sabancı Üniversitesi', 'SU', 'sabanciuniv.edu.tr', 'İstanbul', true),
    ('Koç Üniversitesi', 'KU', 'ku.edu.tr', 'İstanbul', true),
    ('Bilkent Üniversitesi', 'BİLKENT', 'bilkent.edu.tr', 'Ankara', true),
    ('Gazi Üniversitesi', 'GÜ', 'gazi.edu.tr', 'Ankara', true),
    ('Marmara Üniversitesi', 'MÜ', 'marmara.edu.tr', 'İstanbul', true),
    ('İstanbul Üniversitesi', 'İÜ', 'istanbul.edu.tr', 'İstanbul', true)
ON CONFLICT (domain) DO NOTHING;

-- ============================================================
-- Users
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    university_id   UUID REFERENCES universities(id),
    email           VARCHAR(200) UNIQUE NOT NULL,       -- Primary email (edu.tr preferred)
    uni_email       VARCHAR(200) UNIQUE,                -- Linked edu.tr email (for Gmail users)
    uni_email_verified BOOLEAN DEFAULT false,
    username        VARCHAR(50) UNIQUE NOT NULL,
    display_name    VARCHAR(100),
    bio             TEXT,
    avatar_url      TEXT,
    role            VARCHAR(20) DEFAULT 'user',         -- user|verified|org_admin|super_admin
    is_active       BOOLEAN DEFAULT true,
    created_at      TIMESTAMP DEFAULT NOW(),
    updated_at      TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- OTP Store (Redis is primary, this is fallback/audit)
-- ============================================================
CREATE TABLE IF NOT EXISTS otp_audit (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email      VARCHAR(200) NOT NULL,
    used_at    TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- Follows
-- ============================================================
CREATE TABLE IF NOT EXISTS follows (
    follower_id  UUID REFERENCES users(id) ON DELETE CASCADE,
    followee_id  UUID REFERENCES users(id) ON DELETE CASCADE,
    created_at   TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (follower_id, followee_id)
);

-- ============================================================
-- Close Friends
-- ============================================================
CREATE TABLE IF NOT EXISTS close_friends (
    user_id    UUID REFERENCES users(id) ON DELETE CASCADE,
    friend_id  UUID REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, friend_id)
);

-- ============================================================
-- Clubs
-- ============================================================
CREATE TABLE IF NOT EXISTS clubs (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    university_id  UUID REFERENCES universities(id),
    owner_id       UUID REFERENCES users(id),
    name           VARCHAR(200) NOT NULL,
    description    TEXT,
    category       VARCHAR(50),
    logo_url       TEXT,
    is_org_admin   BOOLEAN DEFAULT false,
    is_verified    BOOLEAN DEFAULT false,
    member_count   INTEGER DEFAULT 0,
    created_at     TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- Club Members
-- ============================================================
CREATE TABLE IF NOT EXISTS club_members (
    club_id    UUID REFERENCES clubs(id) ON DELETE CASCADE,
    user_id    UUID REFERENCES users(id) ON DELETE CASCADE,
    role       VARCHAR(20) DEFAULT 'member',  -- member|moderator|admin
    joined_at  TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (club_id, user_id)
);

-- ============================================================
-- Events
-- ============================================================
CREATE TABLE IF NOT EXISTS events (
    id                           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    club_id                      UUID REFERENCES clubs(id),
    creator_id                   UUID REFERENCES users(id),
    university_id                UUID REFERENCES universities(id),
    title                        VARCHAR(300) NOT NULL,
    description                  TEXT,
    theme                        VARCHAR(100),
    is_well_defined              BOOLEAN DEFAULT false,
    tags                         TEXT[],
    event_date                   TIMESTAMP NOT NULL,
    location                     VARCHAR(300),
    external_registration_url    TEXT,
    is_featured_inuniversity     BOOLEAN DEFAULT false,
    is_featured_between          BOOLEAN DEFAULT false,
    featured_by                  UUID REFERENCES users(id),
    max_attendees                INTEGER,
    created_at                   TIMESTAMP DEFAULT NOW()
);

-- ============================================================
-- Event Registrations
-- ============================================================
CREATE TABLE IF NOT EXISTS event_registrations (
    event_id    UUID REFERENCES events(id) ON DELETE CASCADE,
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    registered_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (event_id, user_id)
);

-- ============================================================
-- Content Scores (cross-reference with MongoDB)
-- ============================================================
CREATE TABLE IF NOT EXISTS content_scores (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    content_id          VARCHAR(100) NOT NULL,    -- MongoDB ObjectId
    content_type        VARCHAR(20) NOT NULL,     -- post|event|story
    score               FLOAT DEFAULT 0,
    is_organic_featured BOOLEAN DEFAULT false,
    is_manual_featured  BOOLEAN DEFAULT false,
    scope               VARCHAR(20) DEFAULT 'personal',  -- personal|in_university|between
    university_id       UUID REFERENCES universities(id),
    updated_at          TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_content_scores_scope ON content_scores(scope, score DESC);
CREATE INDEX IF NOT EXISTS idx_users_university ON users(university_id);
CREATE INDEX IF NOT EXISTS idx_events_university ON events(university_id);
CREATE INDEX IF NOT EXISTS idx_clubs_university ON clubs(university_id);
