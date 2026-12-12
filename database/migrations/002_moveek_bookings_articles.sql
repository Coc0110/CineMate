-- Migration 002: Bo sung bang bookings (Dat ve, Ghe, Combo, E-Ticket QR)
-- va bang articles (Tin tuc, Review chuyen sau, Khuyen mai kieu Moveek)

CREATE TABLE IF NOT EXISTS bookings (
    id SERIAL PRIMARY KEY,
    booking_code VARCHAR(24) NOT NULL UNIQUE,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    showtime_id INTEGER NOT NULL REFERENCES showtimes(id) ON DELETE CASCADE,
    seats_json TEXT NOT NULL DEFAULT '[]',
    combos_json TEXT NOT NULL DEFAULT '[]',
    voucher_code VARCHAR(32),
    discount_amount DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    total_amount DOUBLE PRECISION NOT NULL,
    payment_method VARCHAR(32) NOT NULL DEFAULT 'momo',
    status VARCHAR(20) NOT NULL DEFAULT 'confirmed',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS ix_bookings_booking_code ON bookings(booking_code);
CREATE INDEX IF NOT EXISTS ix_bookings_user_id ON bookings(user_id);
CREATE INDEX IF NOT EXISTS ix_bookings_showtime_id ON bookings(showtime_id);

CREATE TABLE IF NOT EXISTS articles (
    id SERIAL PRIMARY KEY,
    title VARCHAR(220) NOT NULL,
    slug VARCHAR(240) NOT NULL UNIQUE,
    category VARCHAR(40) NOT NULL DEFAULT 'news',
    summary TEXT NOT NULL DEFAULT '',
    content TEXT NOT NULL DEFAULT '',
    cover_url VARCHAR(500),
    author_name VARCHAR(100) NOT NULL DEFAULT 'Ban biên tập CineMate',
    movie_id INTEGER REFERENCES movies(id) ON DELETE SET NULL,
    view_count INTEGER NOT NULL DEFAULT 0,
    published_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS ix_articles_slug ON articles(slug);
CREATE INDEX IF NOT EXISTS ix_articles_category ON articles(category);
