"""Khởi tạo dữ liệu mẫu idempotent cho Backend (roles, tài khoản, thể loại, phim, rạp, lịch chiếu, review)."""

from datetime import date, datetime, timedelta, timezone

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.security import UserRole, hash_password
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

    # Nếu đã có phim rồi thì bỏ qua phần seed phim/rạp/lịch chiếu để tránh trùng lặp
    if db.execute(select(Movie.id).limit(1)).scalar_one_or_none() is not None:
        db.commit()
        return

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
            "age_rating": "T16",
            "status": "now_showing",
            "genres": ["sci-fi", "hanh-dong", "phieu-luu"],
        },
        {
            "title": "Đào, Phở và Piano",
            "original_title": "Dao, Pho va Piano",
            "slug": "dao-pho-va-piano",
            "synopsis": "Câu chuyện tình yêu và lòng yêu nước giữa lòng Hà Nội những ngày đông năm 1946.",
            "director": "Phi Tiến Sơn",
            "cast_members": "Doãn Quốc Đam, Cao Thùy Linh",
            "duration_minutes": 100,
            "release_date": today - timedelta(days=30),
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
            "age_rating": "P",
            "status": "now_showing",
            "genres": ["hoat-hinh", "hai-huoc", "phieu-luu"],
        },
        {
            "title": "Lật Mặt 7: Một Điều Ước",
            "original_title": "Lat Mat 7",
            "slug": "lat-mat-7",
            "synopsis": "Câu chuyện cảm động về tình mẫu tử và trách nhiệm của năm người con với người mẹ già.",
            "director": "Lý Hải",
            "cast_members": "Thanh Hiền, Trương Minh Cường",
            "duration_minutes": 138,
            "release_date": today - timedelta(days=5),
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

    # 5. Cinemas & Theaters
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
    db.add_all([cgv, lotte, galaxy, bhd])
    db.flush()

    t_cgv_imax = Theater(cinema_id=cgv.id, name="Phòng 01 - IMAX", hall_type="IMAX", seat_capacity=180)
    t_cgv_2d = Theater(cinema_id=cgv.id, name="Phòng 02 - 2D", hall_type="2D", seat_capacity=120)
    t_lotte_1 = Theater(cinema_id=lotte.id, name="Phòng 01 - Super Plex", hall_type="2D", seat_capacity=150)
    t_galaxy_1 = Theater(cinema_id=galaxy.id, name="Phòng 01 - 2D", hall_type="2D", seat_capacity=130)
    t_bhd_1 = Theater(cinema_id=bhd.id, name="Phòng 01 - 2D", hall_type="2D", seat_capacity=110)
    db.add_all([t_cgv_imax, t_cgv_2d, t_lotte_1, t_galaxy_1, t_bhd_1])
    db.flush()

    # 6. Showtimes
    now = datetime.now(timezone.utc)
    showtimes = [
        Showtime(
            movie_id=movies_by_slug["dune-part-two"].id,
            theater_id=t_cgv_imax.id,
            start_time=now + timedelta(hours=4),
            end_time=now + timedelta(hours=6, minutes=46),
            price=135000,
            language_format="IMAX Phụ đề Việt",
        ),
        Showtime(
            movie_id=movies_by_slug["dune-part-two"].id,
            theater_id=t_cgv_2d.id,
            start_time=now + timedelta(hours=7),
            end_time=now + timedelta(hours=9, minutes=46),
            price=95000,
            language_format="2D Phụ đề Việt",
        ),
        Showtime(
            movie_id=movies_by_slug["mai-2024"].id,
            theater_id=t_galaxy_1.id,
            start_time=now + timedelta(days=1, hours=2),
            end_time=now + timedelta(days=1, hours=4, minutes=11),
            price=95000,
            language_format="Gốc tiếng Việt",
        ),
        Showtime(
            movie_id=movies_by_slug["kung-fu-panda-4"].id,
            theater_id=t_lotte_1.id,
            start_time=now + timedelta(days=1, hours=5),
            end_time=now + timedelta(days=1, hours=6, minutes=34),
            price=85000,
            language_format="Lồng tiếng Việt",
        ),
        Showtime(
            movie_id=movies_by_slug["lat-mat-7"].id,
            theater_id=t_cgv_2d.id,
            start_time=now + timedelta(days=1, hours=8),
            end_time=now + timedelta(days=1, hours=10, minutes=18),
            price=90000,
            language_format="Gốc tiếng Việt",
        ),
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
    db.commit()
