"""Layer 4: Database Tool Calling truy vấn dữ liệu thực tế từ PostgreSQL / SQLite."""

from typing import Any

from sqlalchemy import and_, func, or_, select
from sqlalchemy.orm import Session, joinedload

from app.models.cinema import Cinema, Showtime, Theater
from app.models.movie import Genre, Movie
from app.models.review import Review
from app.services.chatbot.intent_classifier import strip_accents


def _tokenize(query: str) -> list[str]:
    """Tách chuỗi tìm kiếm thành các từ khóa có nghĩa (>= 2 ký tự)."""
    return [tok for tok in (query or "").strip().lower().split() if len(tok) >= 2][:5]


def _query_with_token_fallback(db: Session, base_stmt, token_clauses: list, order_cols: tuple, limit: int, unique: bool = False):
    """Thử khớp chặt (AND) trước; nếu 0 kết quả thì nới lỏng sang OR trên các token."""
    def _exec(stmt):
        res = db.execute(stmt.order_by(*order_cols).limit(limit))
        return (res.unique() if unique else res).scalars().all()

    if not token_clauses:
        return _exec(base_stmt)

    rows = _exec(base_stmt.where(and_(*token_clauses)))
    if not rows and len(token_clauses) > 1:
        rows = _exec(base_stmt.where(or_(*token_clauses)))
    return rows


def search_movies_tool(db: Session, query: str, limit: int = 5) -> list[dict[str, Any]]:
    """Tool `search_movies`: tìm kiếm phim theo tên, đạo diễn, thể loại hoặc nội dung."""
    tokens = _tokenize(query)
    base_stmt = select(Movie).options(joinedload(Movie.genres))
    clauses = [
        or_(
            func.lower(Movie.title).like(f"%{tok}%"),
            func.lower(func.coalesce(Movie.original_title, "")).like(f"%{tok}%"),
            func.lower(Movie.director).like(f"%{tok}%"),
            func.lower(Movie.synopsis).like(f"%{tok}%"),
        )
        for tok in tokens
    ]
    movies = _query_with_token_fallback(
        db, base_stmt, clauses, (Movie.avg_rating.desc(), Movie.review_count.desc()), limit, unique=True
    )
    return [
        {
            "id": m.id,
            "title": m.title,
            "director": m.director,
            "duration_minutes": m.duration_minutes,
            "status": m.status,
            "avg_rating": round(float(m.avg_rating), 2),
            "review_count": m.review_count,
            "genres": [g.name for g in m.genres],
        }
        for m in movies
    ]


def get_showtimes_tool(db: Session, query: str, limit: int = 6) -> list[dict[str, Any]]:
    """Tool `get_showtimes`: tra cứu suất chiếu theo tên phim hoặc tên rạp/thành phố."""
    tokens = _tokenize(query)
    base_stmt = (
        select(Showtime)
        .join(Movie, Showtime.movie_id == Movie.id)
        .join(Theater, Showtime.theater_id == Theater.id)
        .join(Cinema, Theater.cinema_id == Cinema.id)
        .options(
            joinedload(Showtime.movie),
            joinedload(Showtime.theater).joinedload(Theater.cinema),
        )
        .where(Showtime.is_active.is_(True))
    )
    clauses = [
        or_(
            func.lower(Movie.title).like(f"%{tok}%"),
            func.lower(func.coalesce(Movie.original_title, "")).like(f"%{tok}%"),
            func.lower(Cinema.name).like(f"%{tok}%"),
            func.lower(Cinema.brand).like(f"%{tok}%"),
            func.lower(Cinema.city).like(f"%{tok}%"),
        )
        for tok in tokens
    ]
    showtimes = _query_with_token_fallback(db, base_stmt, clauses, (Showtime.start_time.asc(),), limit)
    return [
        {
            "movie_title": s.movie.title,
            "cinema_name": s.theater.cinema.name,
            "city": s.theater.cinema.city,
            "theater_name": s.theater.name,
            "hall_type": s.theater.hall_type,
            "start_time": s.start_time.strftime("%d/%m/%Y %H:%M"),
            "price": int(s.price),
            "language_format": s.language_format,
        }
        for s in showtimes
    ]


def get_reviews_tool(db: Session, query: str, limit: int = 5) -> list[dict[str, Any]]:
    """Tool `get_top_reviews`: lấy điểm đánh giá và nhận xét đã duyệt (hoặc điểm phim từ DB)."""
    tokens = _tokenize(query)
    base_stmt = (
        select(Review)
        .join(Movie, Review.movie_id == Movie.id)
        .options(joinedload(Review.movie), joinedload(Review.user))
        .where(Review.status == "approved")
    )
    clauses = [
        or_(
            func.lower(Movie.title).like(f"%{tok}%"),
            func.lower(func.coalesce(Movie.original_title, "")).like(f"%{tok}%"),
        )
        for tok in tokens
    ]
    reviews = _query_with_token_fallback(
        db, base_stmt, clauses, (Review.helpful_count.desc(), Review.rating.desc()), limit
    )
    if reviews:
        return [
            {
                "movie_title": r.movie.title,
                "avg_rating": round(float(r.movie.avg_rating), 2),
                "author": r.user.full_name if r.user else "Thành viên",
                "rating": r.rating,
                "title": r.title,
                "content": r.content,
            }
            for r in reviews
        ]

    # Fallback khi bảng reviews chưa có bài viết duyệt (dữ liệu sync TMDB dùng avg_rating trên movies)
    movie_stmt = select(Movie).where(Movie.avg_rating > 0)
    movies = _query_with_token_fallback(
        db, movie_stmt, clauses, (Movie.avg_rating.desc(), Movie.review_count.desc()), limit
    )
    return [
        {
            "movie_title": m.title,
            "avg_rating": round(float(m.avg_rating), 2),
            "author": "Tổng hợp CineMate",
            "rating": round(float(m.avg_rating), 1),
            "title": "Đang chiếu" if m.status == "now_showing" else "Sắp chiếu",
            "content": f"{m.review_count} lượt chấm điểm",
        }
        for m in movies
    ]


def recommend_movies_tool(db: Session, query: str, limit: int = 5) -> list[dict[str, Any]]:
    """Tool `recommend_movies`: gợi ý phim đang chiếu / sắp chiếu theo điểm đánh giá hoặc thể loại."""
    norm_q = strip_accents(query)
    if "sap chieu" in norm_q:
        stmt = select(Movie).options(joinedload(Movie.genres)).where(Movie.status == "coming_soon")
    elif "dang chieu" in norm_q or "hom nay" in norm_q:
        stmt = select(Movie).options(joinedload(Movie.genres)).where(Movie.status == "now_showing")
    else:
        stmt = select(Movie).options(joinedload(Movie.genres)).where(Movie.status != "ended")

    # Kiểm tra xem query có nhắc đến thể loại nào không (không phân biệt dấu)
    matched_genre = None
    if norm_q:
        genres = db.execute(select(Genre)).scalars().all()
        for g in genres:
            if strip_accents(g.name) in norm_q or g.slug.lower() in norm_q:
                matched_genre = g.id
                break

    if matched_genre is not None:
        stmt = stmt.join(Movie.genres).where(Genre.id == matched_genre)

    movies = (
        db.execute(stmt.order_by(Movie.avg_rating.desc(), Movie.review_count.desc()).limit(limit))
        .unique()
        .scalars()
        .all()
    )
    return [
        {
            "id": m.id,
            "title": m.title,
            "status": m.status,
            "avg_rating": round(float(m.avg_rating), 2),
            "review_count": m.review_count,
            "genres": [g.name for g in m.genres],
        }
        for m in movies
    ]
