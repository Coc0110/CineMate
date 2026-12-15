"""Khởi tạo dữ liệu mẫu idempotent cho Backend (roles, tài khoản, thể loại, phim, rạp, lịch chiếu, review, vé và bài viết)."""

import json
from datetime import date, datetime, timedelta, timezone

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.security import UserRole, hash_password
from app.models.article import Article
from app.models.booking import Booking
from app.models.cinema import Cinema, Showtime, Theater
from app.models.movie import Genre, Movie, Watchlist
from app.models.review import Review, recalculate_movie_rating
from app.models.user import Role, User


def seed_initial_data(db: Session) -> None:
    """Nạp dữ liệu mẫu nếu database chưa có dữ liệu gốc (an toàn chạy nhiều lần)."""
    # 1. Roles
    role_specs = [
        (UserRole.USER.value, "Người dùng thường: xem phim, lịch chiếu, viết review và chat AI"),
        (UserRole.MODERATOR.value, "Kiểm duyệt viên: duyệt hoặc ẩn bài đánh giá vi phạm"),
        (UserRole.ADMIN.value, "Quản trị viên hệ thống: quản lý phim, rạp, suất chiếu, user"),
    ]
    roles_by_name: dict[str, Role] = {}
    for role_name, desc in role_specs:
        role = db.execute(select(Role).where(Role.name == role_name)).scalar_one_or_none()
        if role is None:
            role = Role(name=role_name, description=desc)
            db.add(role)
            db.flush()
        roles_by_name[role_name] = role

    # 2. Sample Users
    user_specs = [
        ("admin@cinemate.vn", "Admin@123", "Nguyễn Quản Trị", UserRole.ADMIN.value),
        ("mod@cinemate.vn", "Mod@123", "Trần Kiểm Duyệt", UserRole.MODERATOR.value),
        ("user1@cinemate.vn", "User@123", "Lê Minh Anh", UserRole.USER.value),
        ("user2@cinemate.vn", "User@123", "Phạm Hoàng Nam", UserRole.USER.value),
    ]
    users_by_email: dict[str, User] = {}
    for email, raw_pw, full_name, role_name in user_specs:
        user = db.execute(select(User).where(User.email == email)).scalar_one_or_none()
        if user is None:
            user = User(
                email=email,
                password_hash=hash_password(raw_pw),
                full_name=full_name,
                role_id=roles_by_name[role_name].id,
                is_active=True,
            )
            db.add(user)
            db.flush()
        users_by_email[email] = user

    # Nếu đã có phim rồi thì bỏ qua phần seed phim/review để tránh trùng lặp,
    # nhưng vẫn kiểm tra idempotent cho chuỗi rạp mở rộng, bài viết & vé mẫu bên dưới.
    if db.execute(select(Movie.id).limit(1)).scalar_one_or_none() is None:
        _seed_catalog_data(db, users_by_email)

    _seed_moveek_articles_and_booking(db, users_by_email)
    db.commit()


def _seed_catalog_data(db: Session, users_by_email: dict[str, User]) -> None:
    """Seed danh mục thể loại, phim, 6 chuỗi rạp, lịch chiếu 5 ngày, review & watchlist."""

    # 3. Genres
    genre_specs = [
        ("Hành động", "hanh-dong", "Phim nhiều pha hành động, kỹ xảo mãn nhãn"),
        ("Khoa học viễn tưởng", "sci-fi", "Thế giới tương lai, vũ trụ và công nghệ"),
        ("Tâm lý", "tam-ly", "Khai thác chiều sâu nội tâm nhân vật"),
        ("Hài hước", "hai-huoc", "Phim giải trí nhẹ nhàng, hài hước"),
        ("Hoạt hình", "hoat-hinh", "Phim hoạt hình dành cho gia đình và giới trẻ"),
        ("Kinh dị", "kinh-di", "Phim trinh thám, bí ẩn và giật gân"),
        ("Tình cảm", "tinh-cam", "Phim lãng mạn, tình cảm gia đình"),
        ("Phiêu lưu", "phieu-luu", "Hành trình khám phá vùng đất mới"),
    ]
    genres_by_slug: dict[str, Genre] = {}
    for name, slug, desc in genre_specs:
        genre = db.execute(select(Genre).where(Genre.slug == slug)).scalar_one_or_none()
        if genre is None:
            genre = Genre(name=name, slug=slug, description=desc)
            db.add(genre)
            db.flush()
        genres_by_slug[slug] = genre

    # 4. Movies
    today = date.today()
    movie_specs = [
        {
            "title": "Dune: Hành Tinh Cát - Phần 2",
            "original_title": "Dune: Part Two",
            "slug": "dune-part-two",
            "synopsis": "Paul Atreides đồng hành cùng Chani và người Fremen trên hành trình trả thù kẻ đã hủy hoại gia tộc mình.",
            "director": "Denis Villeneuve",
            "cast_members": "Timothée Chalamet, Zendaya, Rebecca Ferguson",
            "duration_minutes": 166,
            "release_date": today - timedelta(days=20),
            "poster_url": "https://image.tmdb.org/t/p/w500/8QdnKQyZDlN6rBSrfU1V5PctfUu.jpg",
            "age_rating": "T16",
            "status": "now_showing",
            "genres": ["sci-fi", "hanh-dong", "phieu-luu"],
        },
        {
            "title": "Đào, Phở và Piano",
            "original_title": "Đào, Phở và Piano",
            "slug": "dao-pho-va-piano",
            "synopsis": "Câu chuyện tình yêu và lòng yêu nước giữa lòng Hà Nội những ngày đông năm 1946.",
            "director": "Phi Tiến Sơn",
            "cast_members": "Doãn Quốc Đam, Cao Thùy Linh",
            "duration_minutes": 100,
            "release_date": today - timedelta(days=30),
            "poster_url": "https://image.tmdb.org/t/p/w500/jWYfucBwXG3ePh97bM5ReT1q65X.jpg",
            "age_rating": "T13",
            "status": "now_showing",
            "genres": ["tam-ly", "tinh-cam"],
        },
        {
            "title": "Mai",
            "original_title": "Mai",
            "slug": "mai-2024",
            "synopsis": "Cuộc đời nhiều thăng trầm của Mai và cuộc gặp gỡ định mệnh với Dương giữa Sài Gòn nhộn nhịp.",
            "director": "Trấn Thành",
            "cast_members": "Phương Anh Đào, Tuấn Trần",
            "duration_minutes": 131,
            "release_date": today - timedelta(days=45),
            "poster_url": "https://image.tmdb.org/t/p/w500/2nF8xD200rcDawuCg5ObxxqA2fC.jpg",
            "age_rating": "T18",
            "status": "now_showing",
            "genres": ["tam-ly", "tinh-cam"],
        },
        {
            "title": "Kung Fu Panda 4",
            "original_title": "Kung Fu Panda 4",
            "slug": "kung-fu-panda-4",
            "synopsis": "Po chuẩn bị trở thành Thủ lĩnh Tinh thần của Thung lũng Bình Yên và tìm kiếm Truyền nhân Rồng mới.",
            "director": "Mike Mitchell",
            "cast_members": "Jack Black, Awkwafina, Viola Davis",
            "duration_minutes": 94,
            "release_date": today - timedelta(days=10),
            "poster_url": "https://image.tmdb.org/t/p/w500/7quq3UOaaB0qNM7TMGMEqqghLck.jpg",
            "age_rating": "P",
            "status": "now_showing",
            "genres": ["hoat-hinh", "hai-huoc", "phieu-luu"],
        },
        {
            "title": "Lật Mặt 7: Một Điều Ước",
            "original_title": "Lật Mặt 7: Một Điều Ước",
            "slug": "lat-mat-7",
            "synopsis": "Câu chuyện cảm động về tình mẫu tử và trách nhiệm của năm người con với người mẹ già.",
            "director": "Lý Hải",
            "cast_members": "Thanh Hiền, Trương Minh Cường",
            "duration_minutes": 138,
            "release_date": today - timedelta(days=5),
            "poster_url": "https://image.tmdb.org/t/p/w500/2mg6ktvWxsOG9iMBP4P1pwOYltk.jpg",
            "age_rating": "K",
            "status": "now_showing",
            "genres": ["tam-ly", "hai-huoc"],
        },
        {
            "title": "Interstellar: Hố Đen Tử Thần",
            "original_title": "Interstellar",
            "slug": "interstellar",
            "synopsis": "Nhóm phi hành gia vượt qua lỗ sâu tìm hành tinh mới cứu nhân loại.",
            "director": "Christopher Nolan",
            "cast_members": "Matthew McConaughey, Anne Hathaway",
            "duration_minutes": 169,
            "release_date": today + timedelta(days=14),
            "poster_url": "https://image.tmdb.org/t/p/w500/if4TI9LbqNIrzkoOgWjX5PZYDYe.jpg",
            "age_rating": "T13",
            "status": "coming_soon",
            "genres": ["sci-fi", "phieu-luu", "tam-ly"],
        },
    ]

    movies_by_slug: dict[str, Movie] = {}
    for spec in movie_specs:
        genre_slugs = spec.pop("genres")
        movie = Movie(**spec)
        movie.genres = [genres_by_slug[s] for s in genre_slugs]
        db.add(movie)
        db.flush()
        movies_by_slug[movie.slug] = movie

    # 5. Cinemas & Theaters (6 chuỗi rạp phổ biến tại TP.HCM & Hà Nội)
    cgv = Cinema(
        name="CGV Vincom Center Bà Triệu",
        brand="CGV",
        address="191 Bà Triệu, Hai Bà Trưng",
        city="Hà Nội",
        phone="19006017",
    )
    lotte = Cinema(
        name="Lotte Cinema Landmark 72",
        brand="Lotte",
        address="Tầng 5 Keangnam Landmark 72, Nam Từ Liêm",
        city="Hà Nội",
        phone="02438378033",
    )
    beta = Cinema(
        name="Beta Cinemas Mỹ Đình",
        brand="Beta",
        address="Tầng hầm B1 Golden Palace, Nam Từ Liêm",
        city="Hà Nội",
        phone="19006383",
    )
    galaxy = Cinema(
        name="Galaxy Nguyễn Du",
        brand="Galaxy",
        address="116 Nguyễn Du, Quận 1",
        city="TP.HCM",
        phone="19002224",
    )
    bhd = Cinema(
        name="BHD Star Bitexco",
        brand="BHD",
        address="2 Hải Triều, Quận 1",
        city="TP.HCM",
        phone="19002099",
    )
    cinestar = Cinema(
        name="Cinestar Quốc Thanh",
        brand="Cinestar",
        address="271 Nguyễn Trãi, Quận 1",
        city="TP.HCM",
        phone="02873008881",
    )
    db.add_all([cgv, lotte, beta, galaxy, bhd, cinestar])
    db.flush()

    t_cgv_imax = Theater(cinema_id=cgv.id, name="Phòng 01 - IMAX", hall_type="IMAX", seat_capacity=180)
    t_cgv_2d = Theater(cinema_id=cgv.id, name="Phòng 02 - 2D", hall_type="2D", seat_capacity=120)
    t_lotte_1 = Theater(cinema_id=lotte.id, name="Phòng 01 - Super Plex", hall_type="2D", seat_capacity=150)
    t_beta_1 = Theater(cinema_id=beta.id, name="Phòng 01 - 2D", hall_type="2D", seat_capacity=110)
    t_galaxy_1 = Theater(cinema_id=galaxy.id, name="Phòng 01 - 2D", hall_type="2D", seat_capacity=130)
    t_bhd_1 = Theater(cinema_id=bhd.id, name="Phòng 01 - 4DX", hall_type="4DX", seat_capacity=110)
    t_cinestar_1 = Theater(cinema_id=cinestar.id, name="Phòng 01 - 2D", hall_type="2D", seat_capacity=120)
    db.add_all([t_cgv_imax, t_cgv_2d, t_lotte_1, t_beta_1, t_galaxy_1, t_bhd_1, t_cinestar_1])
    db.flush()

    # 6. Showtimes (trải dài hôm nay + 4 ngày tới tại cả TP.HCM & Hà Nội)
    now = datetime.now(timezone.utc)
    today_midnight = now.replace(hour=0, minute=0, second=0, microsecond=0)

    def _slot(day_offset: int, hour_utc: int, duration_min: int, movie_slug: str, theater: Theater, price: float, fmt: str) -> Showtime:
        start = today_midnight + timedelta(days=day_offset, hours=hour_utc)
        if day_offset == 0 and start <= now:
            start = now + timedelta(hours=max(1, hour_utc % 6 + 1))
        return Showtime(
            movie_id=movies_by_slug[movie_slug].id,
            theater_id=theater.id,
            start_time=start,
            end_time=start + timedelta(minutes=duration_min),
            price=price,
            language_format=fmt,
        )

    showtimes = [
        _slot(0, 11, 166, "dune-part-two", t_cgv_imax, 145000, "IMAX Phụ đề Việt"),
        _slot(0, 14, 166, "dune-part-two", t_cgv_2d, 95000, "2D Phụ đề Việt"),
        _slot(0, 12, 138, "lat-mat-7", t_galaxy_1, 90000, "2D Gốc tiếng Việt"),
        _slot(0, 13, 131, "mai-2024", t_bhd_1, 125000, "4DX Gốc tiếng Việt"),
        _slot(0, 15, 94, "kung-fu-panda-4", t_cinestar_1, 75000, "2D Lồng tiếng Việt"),
        _slot(1, 10, 131, "mai-2024", t_galaxy_1, 95000, "2D Gốc tiếng Việt"),
        _slot(1, 12, 94, "kung-fu-panda-4", t_lotte_1, 85000, "2D Lồng tiếng Việt"),
        _slot(1, 14, 138, "lat-mat-7", t_cgv_2d, 90000, "2D Gốc tiếng Việt"),
        _slot(1, 16, 100, "dao-pho-va-piano", t_beta_1, 65000, "2D Gốc tiếng Việt"),
        _slot(2, 11, 166, "dune-part-two", t_bhd_1, 135000, "4DX Phụ đề Việt"),
        _slot(2, 13, 138, "lat-mat-7", t_cinestar_1, 79000, "2D Gốc tiếng Việt"),
        _slot(3, 12, 94, "kung-fu-panda-4", t_beta_1, 69000, "2D Lồng tiếng Việt"),
        _slot(4, 14, 166, "dune-part-two", t_cgv_imax, 145000, "IMAX Phụ đề Việt"),
    ]
    db.add_all(showtimes)
    db.flush()

    # 7. Reviews + cập nhật avg_rating
    user1 = users_by_email["user1@cinemate.vn"]
    user2 = users_by_email["user2@cinemate.vn"]
    reviews = [
        Review(
            movie_id=movies_by_slug["dune-part-two"].id,
            user_id=user1.id,
            title="Kỹ xảo IMAX choáng ngợp",
            content="Âm thanh Hans Zimmer và hình ảnh sa mạc Arrakis quá xuất sắc, rất đáng xem ngoài rạp.",
            rating=5,
            is_spoiler=False,
            status="approved",
        ),
        Review(
            movie_id=movies_by_slug["dune-part-two"].id,
            user_id=user2.id,
            title="Nhịp phim hơi chậm nhưng rất cuốn",
            content="Phần giữa hơi dài một chút nhưng trận đánh cuối phim bù lại tất cả.",
            rating=4,
            is_spoiler=False,
            status="approved",
        ),
        Review(
            movie_id=movies_by_slug["lat-mat-7"].id,
            user_id=user1.id,
            title="Phim gia đình lấy nước mắt",
            content="Câu chuyện gần gũi về tình mẹ con, cả gia đình đi xem rất xúc động.",
            rating=5,
            is_spoiler=False,
            status="approved",
        ),
        Review(
            movie_id=movies_by_slug["mai-2024"].id,
            user_id=user2.id,
            title="Diễn xuất chân thực",
            content="Phương Anh Đào nhập vai rất tốt, nhiều phân đoạn chạm đến cảm xúc người xem.",
            rating=4,
            is_spoiler=False,
            status="pending",
        ),
    ]
    db.add_all(reviews)
    db.flush()

    for slug in ("dune-part-two", "lat-mat-7", "mai-2024"):
        recalculate_movie_rating(db, movies_by_slug[slug].id)

    # 8. Watchlist mẫu
    db.add(Watchlist(user_id=user1.id, movie_id=movies_by_slug["interstellar"].id))
    db.flush()


def _seed_moveek_articles_and_booking(
    db: Session, users_by_email: dict[str, User]
) -> None:
    """Seed idempotent 6 bài viết điện ảnh chuẩn Moveek và 1 E-Ticket mẫu cho user1."""
    now = datetime.now(timezone.utc)
    dune = db.execute(select(Movie).where(Movie.slug == "dune-part-two")).scalar_one_or_none()
    lat_mat = db.execute(select(Movie).where(Movie.slug == "lat-mat-7")).scalar_one_or_none()
    panda = db.execute(select(Movie).where(Movie.slug == "kung-fu-panda-4")).scalar_one_or_none()

    article_specs = [
        {
            "title": "Dune: Phần 2 càn quét phòng vé IMAX cuối tuần với 96% đánh giá hài lòng",
            "slug": "dune-phan-2-can-quet-phong-ve-imax",
            "category": "news",
            "summary": "Siêu phẩm khoa học viễn tưởng của Denis Villeneuve dẫn đầu tỷ lệ lấp đầy phòng chiếu IMAX tại TP.HCM và Hà Nội.",
            "content": (
                "Theo số liệu cộng đồng CineMate, Dune: Hành Tinh Cát - Phần 2 đang đạt 96% mức độ hài lòng nhờ phần hình ảnh IMAX tỷ lệ 1.43:1 choáng ngợp và nhạc nền từ Hans Zimmer.\n\n"
                "Các suất chiếu khung giờ vàng 19:00 - 21:00 tại CGV Bà Triệu và BHD Star Bitexco ghi nhận tỷ lệ đặt ghế VIP (hàng D-F) vượt 85%. Khán giả được khuyến nghị đặt trước ít nhất 1 ngày để giữ vị trí trung tâm."
            ),
            "author_name": "Minh Khôi • Tin Điện Ảnh",
            "movie_id": dune.id if dune else None,
            "view_count": 1480,
            "published_at": now - timedelta(hours=3),
        },
        {
            "title": "[Ưu đãi] Nhập mã CINEMATE20 giảm ngay 20% vé xem phim + Combo Bắp Nước",
            "slug": "uu-dai-ma-cinemate20-giam-20-phan-tram",
            "category": "promo",
            "summary": "Áp dụng cho mọi suất chiếu 2D, IMAX và 4DX trên ứng dụng CineMate khi thanh toán qua MoMo, ZaloPay hoặc VNPay.",
            "content": (
                "Tin vui cho các mọt phim! Khi đặt vé chọn ghế trực tiếp trên CineMate, bạn chỉ cần nhập mã CINEMATE20 ở bước Thanh toán để được giảm trực tiếp 20% tổng hóa đơn (bao gồm cả vé VIP, Sweetbox và Combo Bắp Nước).\n\n"
                "Ngoài ra, bạn còn có thể dùng thêm mã MOVEEK15 (giảm 15% cuối tuần) hoặc STUDENT10 (giảm 10% dành cho học sinh - sinh viên)."
            ),
            "author_name": "CineMate Rewards",
            "movie_id": None,
            "view_count": 2310,
            "published_at": now - timedelta(hours=8),
        },
        {
            "title": "Đánh giá Lật Mặt 7: Một Điều Ước — Vì sao khán giả rạp Việt chấm 94% tích cực?",
            "slug": "danh-gia-lat-mat-7-mot-dieu-uoc",
            "category": "review",
            "summary": "Không cần cảnh hành động cháy nổ, Lý Hải vẫn chạm tới trái tim khán giả mọi lứa tuổi bằng câu chuyện gia đình dung dị.",
            "content": (
                "Lật Mặt 7 lựa chọn nhịp kể chậm rãi, tôn vinh tình mẫu tử và sự hy sinh thầm lặng của người mẹ ở vùng quê.\n\n"
                "Điểm sáng lớn nhất nằm ở diễn xuất đồng đều của dàn diễn viên nhiều thế hệ và cách xử lý nút thắt nhẹ nhàng, không bi lụy quá đà. Đây là lựa chọn hàng đầu cho buổi xem phim cuối tuần cùng gia đình."
            ),
            "author_name": "Ngọc Hân • Phê Bình Phim",
            "movie_id": lat_mat.id if lat_mat else None,
            "view_count": 1890,
            "published_at": now - timedelta(days=1),
        },
        {
            "title": "Top 5 rạp có màn hình lớn & âm thanh chuẩn nhất TP.HCM và Hà Nội",
            "slug": "top-5-rap-man-hinh-lon-tphcm-ha-noi",
            "category": "news",
            "summary": "So sánh nhanh trải nghiệm IMAX Laser, 4DX, Super Plex và mức giá vé bình dân tại Beta/Cinestar.",
            "content": (
                "1. CGV Vincom Center Bà Triệu (Hà Nội): Sở hữu phòng chiếu IMAX chuẩn quốc tế.\n"
                "2. BHD Star Bitexco (TP.HCM): Vị trí trung tâm Quận 1, nổi bật với phòng 4DX rung lắc.\n"
                "3. Lotte Cinema Landmark 72: Màn hình Super Plex rộng thoáng.\n"
                "4. Galaxy Nguyễn Du & Cinestar Quốc Thanh: Giá vé dễ tiếp cận, lịch chiếu dày.\n"
                "5. Beta Cinemas Mỹ Đình: Lựa chọn tiết kiệm hàng đầu cho sinh viên."
            ),
            "author_name": "Tuấn Kiệt • Review Rạp",
            "movie_id": None,
            "view_count": 1125,
            "published_at": now - timedelta(days=2),
        },
        {
            "title": "[Video Spotlight] Hậu trường lồng tiếng Kung Fu Panda 4 và hành trình của Po",
            "slug": "video-hau-truong-kung-fu-panda-4",
            "category": "video",
            "summary": "Cùng khám phá phòng thu cùng dàn nghệ sĩ lồng tiếng Việt và trích đoạn hành động đặc sắc nhất phần 4.",
            "content": (
                "Kung Fu Panda 4 mang lại nguồn năng lượng tươi mới với nhân vật cáo Zhen lém lỉnh cùng kẻ phản diện Tắc Kè Hoa đầy biến hóa.\n\n"
                "Phiên bản Lồng tiếng Việt được đầu tư chỉn chu về mảng hài hước, rất phù hợp cho trẻ em và nhóm bạn trẻ giải trí dịp cuối tuần."
            ),
            "author_name": "CineMate Video",
            "movie_id": panda.id if panda else None,
            "view_count": 960,
            "published_at": now - timedelta(days=3),
        },
        {
            "title": "Hướng dẫn dùng Trợ lý AI 5 lớp tìm lịch chiếu & tránh phim không hợp độ tuổi",
            "slug": "huong-dan-tro-ly-ai-5-lop-cinemate",
            "category": "review",
            "summary": "Tận dụng Guardrails và RAG nội bộ để hỏi nhanh suất chiếu theo thành phố hoặc tìm phim theo tâm trạng.",
            "content": (
                "Khác với công cụ tìm kiếm thông thường, Trợ lý CineMate AI kết nối trực tiếp cơ sở dữ liệu lịch chiếu và bảng đánh giá cộng đồng.\n\n"
                "Bạn có thể hỏi trực tiếp: 'Tối nay ở TP.HCM có phim nào hay?', 'So sánh Dune 2 và Interstellar', và nhận phản hồi minh bạch kèm độ trễ & Intent Audit."
            ),
            "author_name": "Đội ngũ Kỹ thuật CineMate",
            "movie_id": None,
            "view_count": 740,
            "published_at": now - timedelta(days=4),
        },
    ]

    for spec in article_specs:
        exists = db.execute(select(Article.id).where(Article.slug == spec["slug"])).scalar_one_or_none()
        if exists is None:
            db.add(Article(**spec))

    # Vé mẫu cho user1 để kiểm thử ngay tab Vé của tôi
    user1 = users_by_email.get("user1@cinemate.vn")
    if user1 is not None:
        existing_booking = db.execute(
            select(Booking.id).where(Booking.booking_code == "CM-882601")
        ).scalar_one_or_none()
        if existing_booking is None:
            first_st = db.execute(select(Showtime).order_by(Showtime.id.asc()).limit(1)).scalar_one_or_none()
            if first_st is not None:
                db.add(
                    Booking(
                        booking_code="CM-882601",
                        user_id=user1.id,
                        showtime_id=first_st.id,
                        seats_json=json.dumps(["D4", "D5"]),
                        combos_json=json.dumps(
                            [
                                {
                                    "id": "combo_couple",
                                    "name": "Combo Couple Sweetbox",
                                    "qty": 1,
                                    "price": 139000.0,
                                }
                            ],
                            ensure_ascii=False,
                        ),
                        voucher_code="CINEMATE20",
                        discount_amount=91800.0,
                        total_amount=367200.0,
                        payment_method="momo",
                        status="confirmed",
                    )
                )
