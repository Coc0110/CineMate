-- =============================================================================
-- 01_seed_sample_data.sql
-- Du lieu mau ban dau cho CineMate (PostgreSQL 16)
-- =============================================================================

-- 1. Roles (3 vai tro bat buoc)
INSERT INTO roles (name, description) VALUES
    ('user', 'Nguoi dung thuong: xem phim, lich chieu, viet review va chat voi AI'),
    ('moderator', 'Kiem duyet vien: duyet/an bai danh gia vi pham va xem log chatbot'),
    ('admin', 'Quan tri vien he thong: quan ly phim, rap, suat chieu, user va thong ke')
ON CONFLICT (name) DO NOTHING;

-- 2. Users mau (mat khau mac dinh: Admin@123 / Mod@123 / User@123 duoc bam bcrypt)
INSERT INTO users (email, password_hash, full_name, role_id)
SELECT 'admin@cinemate.vn', '$2b$12$8I1fV0N5yJ1xP6w3z9G6EeypC5U8kF7P8fQ5xT8yU2Q9p3P2J0P0K', 'Nguyen Quan Tri', r.id
FROM roles r WHERE r.name = 'admin'
ON CONFLICT (email) DO NOTHING;

INSERT INTO users (email, password_hash, full_name, role_id)
SELECT 'mod@cinemate.vn', '$2b$12$8I1fV0N5yJ1xP6w3z9G6EeypC5U8kF7P8fQ5xT8yU2Q9p3P2J0P0K', 'Tran Kiem Duyet', r.id
FROM roles r WHERE r.name = 'moderator'
ON CONFLICT (email) DO NOTHING;

INSERT INTO users (email, password_hash, full_name, role_id)
SELECT 'user1@cinemate.vn', '$2b$12$8I1fV0N5yJ1xP6w3z9G6EeypC5U8kF7P8fQ5xT8yU2Q9p3P2J0P0K', 'Le Minh Anh', r.id
FROM roles r WHERE r.name = 'user'
ON CONFLICT (email) DO NOTHING;

INSERT INTO users (email, password_hash, full_name, role_id)
SELECT 'user2@cinemate.vn', '$2b$12$8I1fV0N5yJ1xP6w3z9G6EeypC5U8kF7P8fQ5xT8yU2Q9p3P2J0P0K', 'Pham Hoang Nam', r.id
FROM roles r WHERE r.name = 'user'
ON CONFLICT (email) DO NOTHING;

-- 3. Genres
INSERT INTO genres (name, slug, description) VALUES
    ('Hanh dong', 'hanh-dong', 'Phim nhieu pha hanh dong, ky xao man nhan'),
    ('Khoa hoc vien tuong', 'sci-fi', 'The gioi tuong lai, vu tru va cong nghe'),
    ('Tam ly', 'tam-ly', 'Khai thac chieu sau noi tam nhan vat'),
    ('Hai huoc', 'hai-huoc', 'Phim giai tri nhe nhang, hai huoc'),
    ('Hoat hinh', 'hoat-hinh', 'Phim hoat hinh danh cho gia dinh va gioi tre'),
    ('Kinh di', 'kinh-di', 'Phim trinh tham, bi an va giat gan'),
    ('Tinh cam', 'tinh-cam', 'Phim lang man, tinh cam gia dinh'),
    ('Phieu luu', 'phieu-luu', 'Hanh trinh kham pha vung dat moi')
ON CONFLICT (slug) DO NOTHING;

-- 4. Movies
INSERT INTO movies (title, original_title, slug, synopsis, director, cast_members, duration_minutes, release_date, age_rating, status) VALUES
    ('Dune: Hanh Tinh Cat - Phan 2', 'Dune: Part Two', 'dune-part-two', 'Paul Atreides dong hanh cung Chani va nguoi Fremen tren hanh trinh tra thu ke da huy hoai gia toc minh.', 'Denis Villeneuve', 'Timothee Chalamet, Zendaya, Rebecca Ferguson', 166, CURRENT_DATE - INTERVAL '20 days', 'T16', 'now_showing'),
    ('Dao, Pho va Piano', 'Dao, Pho va Piano', 'dao-pho-va-piano', 'Cau chuyen tinh yeu va long yeu nuoc giua long Ha Noi nhung ngay dong nam 1946.', 'Phi Tien Son', 'Doan Quoc Dam, Cao Thuy Linh', 100, CURRENT_DATE - INTERVAL '30 days', 'T13', 'now_showing'),
    ('Mai', 'Mai', 'mai-2024', 'Cuoc doi nhieu thang tram cua Mai va cuoc gap go dinh menh voi Duong giua Sai Gon nhon nhip.', 'Tran Thanh', 'Phuong Anh Dao, Tuan Tran', 131, CURRENT_DATE - INTERVAL '45 days', 'T18', 'now_showing'),
    ('Kung Fu Panda 4', 'Kung Fu Panda 4', 'kung-fu-panda-4', 'Po chuan bi tro thanh Thu linh Tinh than cua Thung lung Binh Yen va tim kiem Truyen nhan Rong moi.', 'Mike Mitchell', 'Jack Black, Awkwafina, Viola Davis', 94, CURRENT_DATE - INTERVAL '10 days', 'P', 'now_showing'),
    ('Lat Mat 7: Mot Dieu Uoc', 'Lat Mat 7', 'lat-mat-7', 'Cau chuyen cam dong ve tinh mau tu va trach nhiem cua nam nguoi con voi nguoi me gia.', 'Ly Hai', 'Thanh Hien, Truong Minh Cuong', 138, CURRENT_DATE - INTERVAL '5 days', 'K', 'now_showing'),
    ('Interstellar: Ho Den Tu Than', 'Interstellar', 'interstellar', 'Nhom phi hanh gia vuot qua lo sau tim hanh tinh moi cuu nhan loai.', 'Christopher Nolan', 'Matthew McConaughey, Anne Hathaway', 169, CURRENT_DATE + INTERVAL '14 days', 'T13', 'coming_soon')
ON CONFLICT (slug) DO NOTHING;

-- 5. Movie Genres
INSERT INTO movie_genres (movie_id, genre_id)
SELECT m.id, g.id FROM movies m, genres g
WHERE (m.slug = 'dune-part-two' AND g.slug IN ('sci-fi', 'hanh-dong', 'phieu-luu'))
   OR (m.slug = 'dao-pho-va-piano' AND g.slug IN ('tam-ly', 'tinh-cam'))
   OR (m.slug = 'mai-2024' AND g.slug IN ('tam-ly', 'tinh-cam'))
   OR (m.slug = 'kung-fu-panda-4' AND g.slug IN ('hoat-hinh', 'hai-huoc', 'phieu-luu'))
   OR (m.slug = 'lat-mat-7' AND g.slug IN ('tam-ly', 'hai-huoc'))
   OR (m.slug = 'interstellar' AND g.slug IN ('sci-fi', 'phieu-luu', 'tam-ly'))
ON CONFLICT DO NOTHING;

-- 6. Cinemas & Theaters
INSERT INTO cinemas (name, brand, address, city, phone) VALUES
    ('CGV Vincom Center Ba Trieu', 'CGV', '191 Ba Trieu, Hai Ba Trung', 'Ha Noi', '19006017'),
    ('Lotte Cinema Landmark 72', 'Lotte', 'Tang 5 Keangnam Landmark 72, Nam Tu Liem', 'Ha Noi', '02438378033'),
    ('Galaxy Nguyen Du', 'Galaxy', '116 Nguyen Du, Quan 1', 'TP.HCM', '19002224'),
    ('BHD Star Bitexco', 'BHD', '2 Hai Trieu, Quan 1', 'TP.HCM', '19002099')
ON CONFLICT (name, city) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phong 01 - IMAX', 'IMAX', 180 FROM cinemas c WHERE c.name = 'CGV Vincom Center Ba Trieu'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phong 02 - 2D', '2D', 120 FROM cinemas c WHERE c.name = 'CGV Vincom Center Ba Trieu'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phong 01 - Super Plex', '2D', 150 FROM cinemas c WHERE c.name = 'Lotte Cinema Landmark 72'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phong 01 - 2D', '2D', 130 FROM cinemas c WHERE c.name = 'Galaxy Nguyen Du'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phong 01 - 2D', '2D', 110 FROM cinemas c WHERE c.name = 'BHD Star Bitexco'
ON CONFLICT (cinema_id, name) DO NOTHING;

-- 7. Showtimes
INSERT INTO showtimes (movie_id, theater_id, start_time, end_time, price, language_format)
SELECT m.id, t.id, NOW() + INTERVAL '4 hours', NOW() + INTERVAL '6 hours 46 minutes', 135000, 'IMAX Phu de Viet'
FROM movies m, theaters t
JOIN cinemas c ON c.id = t.cinema_id
WHERE m.slug = 'dune-part-two' AND c.name = 'CGV Vincom Center Ba Trieu' AND t.name = 'Phong 01 - IMAX'
LIMIT 1;

INSERT INTO showtimes (movie_id, theater_id, start_time, end_time, price, language_format)
SELECT m.id, t.id, NOW() + INTERVAL '1 day 2 hours', NOW() + INTERVAL '1 day 4 hours 11 minutes', 95000, 'Goc tieng Viet'
FROM movies m, theaters t
JOIN cinemas c ON c.id = t.cinema_id
WHERE m.slug = 'mai-2024' AND c.name = 'Galaxy Nguyen Du'
LIMIT 1;

INSERT INTO showtimes (movie_id, theater_id, start_time, end_time, price, language_format)
SELECT m.id, t.id, NOW() + INTERVAL '1 day 5 hours', NOW() + INTERVAL '1 day 6 hours 34 minutes', 85000, 'Long tieng Viet'
FROM movies m, theaters t
JOIN cinemas c ON c.id = t.cinema_id
WHERE m.slug = 'kung-fu-panda-4' AND c.name = 'Lotte Cinema Landmark 72'
LIMIT 1;

-- 8. Reviews (Trigger se tu dong cap nhat avg_rating & review_count)
INSERT INTO reviews (movie_id, user_id, title, content, rating, is_spoiler, status)
SELECT m.id, u.id, 'Ky xao IMAX choang ngop', 'Am thanh Hans Zimmer va hinh anh sa mac Arrakis qua xuat sac, rat dang xem ngoai rap.', 5, FALSE, 'approved'
FROM movies m, users u WHERE m.slug = 'dune-part-two' AND u.email = 'user1@cinemate.vn'
ON CONFLICT (movie_id, user_id) DO NOTHING;

INSERT INTO reviews (movie_id, user_id, title, content, rating, is_spoiler, status)
SELECT m.id, u.id, 'Nhip phim hoi cham nhung rat cuon', 'Phan giua hoi dai mot chut nhung tran danh cuoi phim bu lai tat ca.', 4, FALSE, 'approved'
FROM movies m, users u WHERE m.slug = 'dune-part-two' AND u.email = 'user2@cinemate.vn'
ON CONFLICT (movie_id, user_id) DO NOTHING;

INSERT INTO reviews (movie_id, user_id, title, content, rating, is_spoiler, status)
SELECT m.id, u.id, 'Phim gia dinh lay nuoc mat', 'Cau chuyen gan gui ve tinh me con, ca gia dinh di xem rat xuc dong.', 5, FALSE, 'approved'
FROM movies m, users u WHERE m.slug = 'lat-mat-7' AND u.email = 'user1@cinemate.vn'
ON CONFLICT (movie_id, user_id) DO NOTHING;

-- 9. Refresh Materialized Views
REFRESH MATERIALIZED VIEW mv_top_movies_stats;
REFRESH MATERIALIZED VIEW mv_rating_distribution;
REFRESH MATERIALIZED VIEW mv_chatbot_audit_daily;
