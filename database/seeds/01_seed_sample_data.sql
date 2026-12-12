-- =============================================================================
-- 01_seed_sample_data.sql
-- Du lieu mau ban dau cho CineMate (PostgreSQL 16)
-- =============================================================================

-- 1. Roles (3 vai trò bắt buộc)
INSERT INTO roles (name, description) VALUES
    ('user', 'Người dùng thường: xem phim, lịch chiếu, viết review và chat với AI'),
    ('moderator', 'Kiểm duyệt viên: duyệt hoặc ẩn bài đánh giá vi phạm và xem log chatbot'),
    ('admin', 'Quản trị viên hệ thống: quản lý phim, rạp, suất chiếu, user và thống kê')
ON CONFLICT (name) DO NOTHING;

-- 2. Users mẫu (mật khẩu mặc định: Admin@123 / Mod@123 / User@123 được băm bcrypt)
INSERT INTO users (email, password_hash, full_name, role_id)
SELECT 'admin@cinemate.vn', '$2b$12$8I1fV0N5yJ1xP6w3z9G6EeypC5U8kF7P8fQ5xT8yU2Q9p3P2J0P0K', 'Nguyễn Quản Trị', r.id
FROM roles r WHERE r.name = 'admin'
ON CONFLICT (email) DO NOTHING;

INSERT INTO users (email, password_hash, full_name, role_id)
SELECT 'mod@cinemate.vn', '$2b$12$8I1fV0N5yJ1xP6w3z9G6EeypC5U8kF7P8fQ5xT8yU2Q9p3P2J0P0K', 'Trần Kiểm Duyệt', r.id
FROM roles r WHERE r.name = 'moderator'
ON CONFLICT (email) DO NOTHING;

INSERT INTO users (email, password_hash, full_name, role_id)
SELECT 'user1@cinemate.vn', '$2b$12$8I1fV0N5yJ1xP6w3z9G6EeypC5U8kF7P8fQ5xT8yU2Q9p3P2J0P0K', 'Lê Minh Anh', r.id
FROM roles r WHERE r.name = 'user'
ON CONFLICT (email) DO NOTHING;

INSERT INTO users (email, password_hash, full_name, role_id)
SELECT 'user2@cinemate.vn', '$2b$12$8I1fV0N5yJ1xP6w3z9G6EeypC5U8kF7P8fQ5xT8yU2Q9p3P2J0P0K', 'Phạm Hoàng Nam', r.id
FROM roles r WHERE r.name = 'user'
ON CONFLICT (email) DO NOTHING;

-- 3. Genres
INSERT INTO genres (name, slug, description) VALUES
    ('Hành động', 'hanh-dong', 'Phim nhiều pha hành động, kỹ xảo mãn nhãn'),
    ('Khoa học viễn tưởng', 'sci-fi', 'Thế giới tương lai, vũ trụ và công nghệ'),
    ('Tâm lý', 'tam-ly', 'Khai thác chiều sâu nội tâm nhân vật'),
    ('Hài hước', 'hai-huoc', 'Phim giải trí nhẹ nhàng, hài hước'),
    ('Hoạt hình', 'hoat-hinh', 'Phim hoạt hình dành cho gia đình và giới trẻ'),
    ('Kinh dị', 'kinh-di', 'Phim trinh thám, bí ẩn và giật gân'),
    ('Tình cảm', 'tinh-cam', 'Phim lãng mạn, tình cảm gia đình'),
    ('Phiêu lưu', 'phieu-luu', 'Hành trình khám phá vùng đất mới')
ON CONFLICT (slug) DO NOTHING;

-- 4. Movies
INSERT INTO movies (title, original_title, slug, synopsis, director, cast_members, duration_minutes, release_date, age_rating, status) VALUES
    ('Dune: Hành Tinh Cát - Phần 2', 'Dune: Part Two', 'dune-part-two', 'Paul Atreides đồng hành cùng Chani và người Fremen trên hành trình trả thù kẻ đã hủy hoại gia tộc mình.', 'Denis Villeneuve', 'Timothée Chalamet, Zendaya, Rebecca Ferguson', 166, CURRENT_DATE - INTERVAL '20 days', 'T16', 'now_showing'),
    ('Đào, Phở và Piano', 'Đào, Phở và Piano', 'dao-pho-va-piano', 'Câu chuyện tình yêu và lòng yêu nước giữa lòng Hà Nội những ngày đông năm 1946.', 'Phi Tiến Sơn', 'Doãn Quốc Đam, Cao Thùy Linh', 100, CURRENT_DATE - INTERVAL '30 days', 'T13', 'now_showing'),
    ('Mai', 'Mai', 'mai-2024', 'Cuộc đời nhiều thăng trầm của Mai và cuộc gặp gỡ định mệnh với Dương giữa Sài Gòn nhộn nhịp.', 'Trấn Thành', 'Phương Anh Đào, Tuấn Trần', 131, CURRENT_DATE - INTERVAL '45 days', 'T18', 'now_showing'),
    ('Kung Fu Panda 4', 'Kung Fu Panda 4', 'kung-fu-panda-4', 'Po chuẩn bị trở thành Thủ lĩnh Tinh thần của Thung lũng Bình Yên và tìm kiếm Truyền nhân Rồng mới.', 'Mike Mitchell', 'Jack Black, Awkwafina, Viola Davis', 94, CURRENT_DATE - INTERVAL '10 days', 'P', 'now_showing'),
    ('Lật Mặt 7: Một Điều Ước', 'Lật Mặt 7: Một Điều Ước', 'lat-mat-7', 'Câu chuyện cảm động về tình mẫu tử và trách nhiệm của năm người con với người mẹ già.', 'Lý Hải', 'Thanh Hiền, Trương Minh Cường', 138, CURRENT_DATE - INTERVAL '5 days', 'K', 'now_showing'),
    ('Interstellar: Hố Đen Tử Thần', 'Interstellar', 'interstellar', 'Nhóm phi hành gia vượt qua lỗ sâu tìm hành tinh mới cứu nhân loại.', 'Christopher Nolan', 'Matthew McConaughey, Anne Hathaway', 169, CURRENT_DATE + INTERVAL '14 days', 'T13', 'coming_soon')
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
    ('CGV Vincom Center Bà Triệu', 'CGV', '191 Bà Triệu, Hai Bà Trưng', 'Hà Nội', '19006017'),
    ('Lotte Cinema Landmark 72', 'Lotte', 'Tầng 5 Keangnam Landmark 72, Nam Từ Liêm', 'Hà Nội', '02438378033'),
    ('Beta Cinemas Mỹ Đình', 'Beta', 'Tầng hầm B1 Golden Palace, Nam Từ Liêm', 'Hà Nội', '19006383'),
    ('Galaxy Nguyễn Du', 'Galaxy', '116 Nguyễn Du, Quận 1', 'TP.HCM', '19002224'),
    ('BHD Star Bitexco', 'BHD', '2 Hải Triều, Quận 1', 'TP.HCM', '19002099'),
    ('Cinestar Quốc Thanh', 'Cinestar', '271 Nguyễn Trãi, Quận 1', 'TP.HCM', '02873008881')
ON CONFLICT (name, city) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phòng 01 - IMAX', 'IMAX', 180 FROM cinemas c WHERE c.name = 'CGV Vincom Center Bà Triệu'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phòng 02 - 2D', '2D', 120 FROM cinemas c WHERE c.name = 'CGV Vincom Center Bà Triệu'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phòng 01 - Super Plex', '2D', 150 FROM cinemas c WHERE c.name = 'Lotte Cinema Landmark 72'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phòng 01 - 2D', '2D', 110 FROM cinemas c WHERE c.name = 'Beta Cinemas Mỹ Đình'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phòng 01 - 2D', '2D', 130 FROM cinemas c WHERE c.name = 'Galaxy Nguyễn Du'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phòng 01 - 4DX', '4DX', 110 FROM cinemas c WHERE c.name = 'BHD Star Bitexco'
ON CONFLICT (cinema_id, name) DO NOTHING;

INSERT INTO theaters (cinema_id, name, hall_type, seat_capacity)
SELECT c.id, 'Phòng 01 - 2D', '2D', 120 FROM cinemas c WHERE c.name = 'Cinestar Quốc Thanh'
ON CONFLICT (cinema_id, name) DO NOTHING;

-- 7. Showtimes
INSERT INTO showtimes (movie_id, theater_id, start_time, end_time, price, language_format)
SELECT m.id, t.id, NOW() + INTERVAL '4 hours', NOW() + INTERVAL '6 hours 46 minutes', 135000, 'IMAX Phụ đề Việt'
FROM movies m, theaters t
JOIN cinemas c ON c.id = t.cinema_id
WHERE m.slug = 'dune-part-two' AND c.name = 'CGV Vincom Center Bà Triệu' AND t.name = 'Phòng 01 - IMAX'
LIMIT 1;

INSERT INTO showtimes (movie_id, theater_id, start_time, end_time, price, language_format)
SELECT m.id, t.id, NOW() + INTERVAL '1 day 2 hours', NOW() + INTERVAL '1 day 4 hours 11 minutes', 95000, 'Gốc tiếng Việt'
FROM movies m, theaters t
JOIN cinemas c ON c.id = t.cinema_id
WHERE m.slug = 'mai-2024' AND c.name = 'Galaxy Nguyễn Du'
LIMIT 1;

INSERT INTO showtimes (movie_id, theater_id, start_time, end_time, price, language_format)
SELECT m.id, t.id, NOW() + INTERVAL '1 day 5 hours', NOW() + INTERVAL '1 day 6 hours 34 minutes', 85000, 'Lồng tiếng Việt'
FROM movies m, theaters t
JOIN cinemas c ON c.id = t.cinema_id
WHERE m.slug = 'kung-fu-panda-4' AND c.name = 'Lotte Cinema Landmark 72'
LIMIT 1;

-- 8. Reviews (Trigger sẽ tự động cập nhật avg_rating & review_count)
INSERT INTO reviews (movie_id, user_id, title, content, rating, is_spoiler, status)
SELECT m.id, u.id, 'Kỹ xảo IMAX choáng ngợp', 'Âm thanh Hans Zimmer và hình ảnh sa mạc Arrakis quá xuất sắc, rất đáng xem ngoài rạp.', 5, FALSE, 'approved'
FROM movies m, users u WHERE m.slug = 'dune-part-two' AND u.email = 'user1@cinemate.vn'
ON CONFLICT (movie_id, user_id) DO NOTHING;

INSERT INTO reviews (movie_id, user_id, title, content, rating, is_spoiler, status)
SELECT m.id, u.id, 'Nhịp phim hơi chậm nhưng rất cuốn', 'Phần giữa hơi dài một chút nhưng trận đánh cuối phim bù lại tất cả.', 4, FALSE, 'approved'
FROM movies m, users u WHERE m.slug = 'dune-part-two' AND u.email = 'user2@cinemate.vn'
ON CONFLICT (movie_id, user_id) DO NOTHING;

INSERT INTO reviews (movie_id, user_id, title, content, rating, is_spoiler, status)
SELECT m.id, u.id, 'Phim gia đình lấy nước mắt', 'Câu chuyện gần gũi về tình mẹ con, cả gia đình đi xem rất xúc động.', 5, FALSE, 'approved'
FROM movies m, users u WHERE m.slug = 'lat-mat-7' AND u.email = 'user1@cinemate.vn'
ON CONFLICT (movie_id, user_id) DO NOTHING;

-- 9. Refresh Materialized Views
REFRESH MATERIALIZED VIEW mv_top_movies_stats;
REFRESH MATERIALIZED VIEW mv_rating_distribution;
REFRESH MATERIALIZED VIEW mv_chatbot_audit_daily;
