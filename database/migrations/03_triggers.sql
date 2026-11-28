-- =============================================================================
-- 03_triggers.sql
-- Triggers tu dong cap nhat updated_at, avg_rating, review_count & helpful_count
-- =============================================================================

-- 1. Ham va Triggers cap nhat updated_at tu dong
CREATE OR REPLACE FUNCTION fn_update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_users_updated_at ON users;
CREATE TRIGGER trg_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION fn_update_timestamp();

DROP TRIGGER IF EXISTS trg_movies_updated_at ON movies;
CREATE TRIGGER trg_movies_updated_at
BEFORE UPDATE ON movies
FOR EACH ROW EXECUTE FUNCTION fn_update_timestamp();

DROP TRIGGER IF EXISTS trg_reviews_updated_at ON reviews;
CREATE TRIGGER trg_reviews_updated_at
BEFORE UPDATE ON reviews
FOR EACH ROW EXECUTE FUNCTION fn_update_timestamp();

DROP TRIGGER IF EXISTS trg_chat_sessions_updated_at ON chat_sessions;
CREATE TRIGGER trg_chat_sessions_updated_at
BEFORE UPDATE ON chat_sessions
FOR EACH ROW EXECUTE FUNCTION fn_update_timestamp();

-- 2. Trigger tu dong tinh lai avg_rating va review_count tren bang movies
CREATE OR REPLACE FUNCTION fn_recalculate_movie_rating_stats()
RETURNS TRIGGER AS $$
DECLARE
    v_movie_id INTEGER;
BEGIN
    v_movie_id := COALESCE(NEW.movie_id, OLD.movie_id);

    UPDATE movies
    SET
        avg_rating = COALESCE((
            SELECT ROUND(AVG(rating)::NUMERIC, 2)
            FROM reviews
            WHERE movie_id = v_movie_id AND status = 'approved'
        ), 0.00),
        review_count = (
            SELECT COUNT(*)
            FROM reviews
            WHERE movie_id = v_movie_id AND status = 'approved'
        )
    WHERE id = v_movie_id;

    -- Neu chuyen review sang movie khac (hiem gap nhung an toan)
    IF TG_OP = 'UPDATE' AND OLD.movie_id <> NEW.movie_id THEN
        UPDATE movies
        SET
            avg_rating = COALESCE((
                SELECT ROUND(AVG(rating)::NUMERIC, 2)
                FROM reviews
                WHERE movie_id = OLD.movie_id AND status = 'approved'
            ), 0.00),
            review_count = (
                SELECT COUNT(*)
                FROM reviews
                WHERE movie_id = OLD.movie_id AND status = 'approved'
            )
        WHERE id = OLD.movie_id;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_reviews_sync_movie_stats ON reviews;
CREATE TRIGGER trg_reviews_sync_movie_stats
AFTER INSERT OR UPDATE OF rating, status, movie_id OR DELETE ON reviews
FOR EACH ROW EXECUTE FUNCTION fn_recalculate_movie_rating_stats();

-- 3. Trigger dong bo helpful_count tren bang reviews tu bang review_votes
CREATE OR REPLACE FUNCTION fn_sync_review_helpful_count()
RETURNS TRIGGER AS $$
DECLARE
    v_review_id INTEGER;
BEGIN
    v_review_id := COALESCE(NEW.review_id, OLD.review_id);

    UPDATE reviews
    SET helpful_count = (
        SELECT COUNT(*)
        FROM review_votes
        WHERE review_id = v_review_id AND is_helpful = TRUE
    )
    WHERE id = v_review_id;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_review_votes_sync_count ON review_votes;
CREATE TRIGGER trg_review_votes_sync_count
AFTER INSERT OR UPDATE OR DELETE ON review_votes
FOR EACH ROW EXECUTE FUNCTION fn_sync_review_helpful_count();
