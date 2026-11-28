-- =============================================================================
-- 02_indexes_fts.sql
-- B-Tree Composite Indexes & GIN Full-Text Search Indexes cho PostgreSQL 16
-- =============================================================================

-- 1. GIN Full-Text Search Index tren bang movies (ten phim, mo ta, dao dien)
CREATE INDEX IF NOT EXISTS idx_movies_fts_gin
ON movies
USING GIN (
    to_tsvector(
        'simple',
        coalesce(title, '') || ' ' ||
        coalesce(original_title, '') || ' ' ||
        coalesce(synopsis, '') || ' ' ||
        coalesce(director, '')
    )
);

-- 2. GIN Full-Text Search Index tren bang reviews (tieu de va noi dung review)
CREATE INDEX IF NOT EXISTS idx_reviews_fts_gin
ON reviews
USING GIN (
    to_tsvector(
        'simple',
        coalesce(title, '') || ' ' || coalesce(content, '')
    )
);

-- 3. B-Tree Composite Indexes toi uu truy van loc va sap xep
CREATE INDEX IF NOT EXISTS idx_movies_status_rating
ON movies (status, avg_rating DESC, release_date DESC);

CREATE INDEX IF NOT EXISTS idx_showtimes_movie_start
ON showtimes (movie_id, start_time)
WHERE is_active = TRUE;

CREATE INDEX IF NOT EXISTS idx_showtimes_theater_start
ON showtimes (theater_id, start_time);

CREATE INDEX IF NOT EXISTS idx_reviews_movie_status_created
ON reviews (movie_id, status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_chat_messages_session_created
ON chat_messages (session_id, created_at ASC);

CREATE INDEX IF NOT EXISTS idx_chat_messages_audit
ON chat_messages (guardrail_blocked, intent, created_at DESC);
