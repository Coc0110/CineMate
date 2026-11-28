-- =============================================================================
-- 05_materialized_views.sql
-- Materialized Views cho Dashboard Admin & Bao cao thong ke MAN104
-- =============================================================================

-- 1. Top phim theo diem danh gia, luot review va lich chieu sap toi
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_top_movies_stats AS
SELECT
    m.id AS movie_id,
    m.title,
    m.status,
    m.avg_rating,
    m.review_count,
    COUNT(DISTINCT s.id) FILTER (WHERE s.is_active = TRUE AND s.start_time >= NOW()) AS upcoming_showtimes,
    COUNT(DISTINCT w.user_id) AS watchlist_count
FROM movies m
LEFT JOIN showtimes s ON s.movie_id = m.id
LEFT JOIN watchlist w ON w.movie_id = m.id
GROUP BY m.id, m.title, m.status, m.avg_rating, m.review_count;

CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_top_movies_stats_id
ON mv_top_movies_stats (movie_id);

-- 2. Phan bo so sao danh gia (1..5 sao) theo tung phim
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_rating_distribution AS
SELECT
    m.id AS movie_id,
    m.title,
    COUNT(r.id) FILTER (WHERE r.status = 'approved' AND r.rating = 5) AS star_5,
    COUNT(r.id) FILTER (WHERE r.status = 'approved' AND r.rating = 4) AS star_4,
    COUNT(r.id) FILTER (WHERE r.status = 'approved' AND r.rating = 3) AS star_3,
    COUNT(r.id) FILTER (WHERE r.status = 'approved' AND r.rating = 2) AS star_2,
    COUNT(r.id) FILTER (WHERE r.status = 'approved' AND r.rating = 1) AS star_1
FROM movies m
LEFT JOIN reviews r ON r.movie_id = m.id
GROUP BY m.id, m.title;

CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_rating_distribution_id
ON mv_rating_distribution (movie_id);

-- 3. Thong ke kiem toan Chatbot AI theo ngay, intent va provider
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_chatbot_audit_daily AS
SELECT
    DATE(created_at) AS log_date,
    COALESCE(intent, 'UNKNOWN') AS intent,
    COALESCE(provider, 'none') AS provider,
    COUNT(*) AS total_messages,
    COUNT(*) FILTER (WHERE guardrail_blocked = TRUE) AS blocked_messages,
    ROUND(AVG(latency_ms)::NUMERIC, 2) AS avg_latency_ms
FROM chat_messages
WHERE sender = 'assistant'
GROUP BY DATE(created_at), COALESCE(intent, 'UNKNOWN'), COALESCE(provider, 'none');
