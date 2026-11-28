-- =============================================================================
-- 04_procedures_transactions.sql
-- Stored Procedures / Functions voi giao dich ACID & Full-Text Search
-- =============================================================================

-- 1. Stored Procedure dang hoac cap nhat review trong 1 giao dich ACID
CREATE OR REPLACE PROCEDURE sp_submit_or_update_review(
    IN p_movie_id INTEGER,
    IN p_user_id INTEGER,
    IN p_title VARCHAR(200),
    IN p_content TEXT,
    IN p_rating INTEGER,
    IN p_is_spoiler BOOLEAN DEFAULT FALSE
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_movie_exists BOOLEAN;
    v_user_active BOOLEAN;
BEGIN
    SELECT EXISTS(SELECT 1 FROM movies WHERE id = p_movie_id) INTO v_movie_exists;
    IF NOT v_movie_exists THEN
        RAISE EXCEPTION 'Movie id % does not exist', p_movie_id;
    END IF;

    SELECT is_active INTO v_user_active FROM users WHERE id = p_user_id;
    IF v_user_active IS DISTINCT FROM TRUE THEN
        RAISE EXCEPTION 'User id % is missing or inactive', p_user_id;
    END IF;

    IF p_rating < 1 OR p_rating > 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5';
    END IF;

    IF char_length(trim(coalesce(p_content, ''))) < 10 THEN
        RAISE EXCEPTION 'Review content must be at least 10 characters';
    END IF;

    INSERT INTO reviews (movie_id, user_id, title, content, rating, is_spoiler, status)
    VALUES (p_movie_id, p_user_id, trim(p_title), trim(p_content), p_rating, p_is_spoiler, 'approved')
    ON CONFLICT (movie_id, user_id)
    DO UPDATE SET
        title = EXCLUDED.title,
        content = EXCLUDED.content,
        rating = EXCLUDED.rating,
        is_spoiler = EXCLUDED.is_spoiler,
        status = 'approved',
        updated_at = NOW();
END;
$$;

-- 2. Stored Procedure kiem duyet review danh cho Moderator / Admin
CREATE OR REPLACE PROCEDURE sp_moderate_review(
    IN p_review_id INTEGER,
    IN p_moderator_id INTEGER,
    IN p_new_status VARCHAR(20),
    IN p_note VARCHAR(255) DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_role_name VARCHAR(32);
BEGIN
    SELECT r.name INTO v_role_name
    FROM users u
    JOIN roles r ON r.id = u.role_id
    WHERE u.id = p_moderator_id AND u.is_active = TRUE;

    IF v_role_name NOT IN ('moderator', 'admin') THEN
        RAISE EXCEPTION 'User % does not have moderation permission', p_moderator_id;
    END IF;

    IF p_new_status NOT IN ('pending', 'approved', 'rejected') THEN
        RAISE EXCEPTION 'Invalid review status: %', p_new_status;
    END IF;

    UPDATE reviews
    SET
        status = p_new_status,
        moderated_by = p_moderator_id,
        moderation_note = p_note,
        updated_at = NOW()
    WHERE id = p_review_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Review id % not found', p_review_id;
    END IF;
END;
$$;

-- 3. Function tim kiem phim bang PostgreSQL Full-Text Search (GIN)
CREATE OR REPLACE FUNCTION fn_search_movies_fts(
    p_query TEXT,
    p_limit INTEGER DEFAULT 10
)
RETURNS TABLE (
    id INTEGER,
    title VARCHAR(255),
    original_title VARCHAR(255),
    director VARCHAR(150),
    avg_rating NUMERIC(3, 2),
    review_count INTEGER,
    rank REAL
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        m.id,
        m.title,
        m.original_title,
        m.director,
        m.avg_rating,
        m.review_count,
        ts_rank(
            to_tsvector(
                'simple',
                coalesce(m.title, '') || ' ' ||
                coalesce(m.original_title, '') || ' ' ||
                coalesce(m.synopsis, '') || ' ' ||
                coalesce(m.director, '')
            ),
            plainto_tsquery('simple', coalesce(p_query, ''))
        ) AS rank
    FROM movies m
    WHERE
        trim(coalesce(p_query, '')) = ''
        OR to_tsvector(
            'simple',
            coalesce(m.title, '') || ' ' ||
            coalesce(m.original_title, '') || ' ' ||
            coalesce(m.synopsis, '') || ' ' ||
            coalesce(m.director, '')
        ) @@ plainto_tsquery('simple', p_query)
        OR m.title ILIKE '%' || p_query || '%'
    ORDER BY rank DESC, m.avg_rating DESC, m.review_count DESC
    LIMIT GREATEST(1, LEAST(p_limit, 50));
$$;
