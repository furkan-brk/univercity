-- ============================================================
-- Sprint 2: Posts, Likes, Comments, Follow Stats
-- ============================================================

-- Posts table (replaces MongoDB for Sprint 2 simplicity)
CREATE TABLE IF NOT EXISTS posts (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id           UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    university_id       UUID REFERENCES universities(id),
    type                VARCHAR(20) NOT NULL DEFAULT 'tweet',  -- tweet|photo|video|blog
    content             TEXT,
    media_urls          TEXT[] DEFAULT '{}',
    tags                TEXT[] DEFAULT '{}',
    like_count          INTEGER DEFAULT 0,
    comment_count       INTEGER DEFAULT 0,
    save_count          INTEGER DEFAULT 0,
    scope               VARCHAR(20) DEFAULT 'in_university',  -- personal|in_university|between
    is_organic_featured BOOLEAN DEFAULT false,
    is_manual_featured  BOOLEAN DEFAULT false,
    created_at          TIMESTAMP DEFAULT NOW(),
    updated_at          TIMESTAMP DEFAULT NOW()
);

-- Post likes
CREATE TABLE IF NOT EXISTS post_likes (
    post_id     UUID REFERENCES posts(id) ON DELETE CASCADE,
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    created_at  TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (post_id, user_id)
);

-- Post saves (bookmarks)
CREATE TABLE IF NOT EXISTS post_saves (
    post_id     UUID REFERENCES posts(id) ON DELETE CASCADE,
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    created_at  TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (post_id, user_id)
);

-- Comments
CREATE TABLE IF NOT EXISTS comments (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id     UUID REFERENCES posts(id) ON DELETE CASCADE NOT NULL,
    author_id   UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    content     TEXT NOT NULL,
    created_at  TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_posts_university_scope ON posts(university_id, scope, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_posts_author ON posts(author_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_posts_scope_date ON posts(scope, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_comments_post ON comments(post_id, created_at ASC);

-- User stats view (followers/following/posts count)
CREATE OR REPLACE VIEW user_stats AS
    SELECT
        u.id,
        COUNT(DISTINCT f_in.follower_id)  AS followers,
        COUNT(DISTINCT f_out.followee_id) AS following,
        COUNT(DISTINCT p.id)              AS post_count
    FROM users u
    LEFT JOIN follows f_in  ON f_in.followee_id  = u.id
    LEFT JOIN follows f_out ON f_out.follower_id = u.id
    LEFT JOIN posts   p     ON p.author_id        = u.id
    GROUP BY u.id;
