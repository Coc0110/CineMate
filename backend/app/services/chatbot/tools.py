"""Layer 4: Database Tool Calling truy vấn dữ liệu thực tế từ PostgreSQL / SQLite."""

from typing import Any

from sqlalchemy import and_, func, or_, select
from sqlalchemy.orm import Session, joinedload

from app.models.cinema import Cinema, Showtime, Theater
from app.models.movie import Genre, Movie
from app.models.review import Review


def _tokenize(query: str) -> list[str]:
    """Tách chuỗi tìm kiếm thành các từ khóa có nghĩa (>= 2 ký tự)."""
    return [tok for tok in (query or "").strip().lower().split() if len(tok) >= 2][:5]


def search_movies_tool(db: Session, query: str, limit: int = 5) -> list[dict[str, Any]]:
    """Tool `search_movies`: tìm kiếm phim theo tên, đạo diễn, thể loại hoặc nội dung."""
    tokens = _tokenize(query)
    stmt = select(Movie).options(joinedload(Movie.genres))
    if tokens:
        stmt = stmt.where(
            and_(
                *[
                    or_(
                        func.lower(Movie.title).like(f"%{tok}%"),
                        func.lower(func.coalesce(Movie.original_title, "")).like(f"%{tok}%"),
                        func.lower(Movie.director).like(f"%{tok}%"),
                        func.lower(Movie.synopsis).like(f"%{tok}%"),
                    )
                    for tok in tokens
                ]
            )
        )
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
    stmt = (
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
    if tokens:
        stmt = stmt.where(
            and_(
                *[
                    or_(
                        func.lower(Movie.title).like(f"%{tok}%"),
                        func.lower(func.coalesce(Movie.original_title, "")).like(f"%{tok}%"),
                        func.lower(Cinema.name).like(f"%{tok}%"),
                        func.lower(Cinema.brand).like(f"%{tok}%"),
                        func.lower(Cinema.city).like(f"%{tok}%"),
                    )
                    for tok in tokens
                ]
            )
        )
    showtimes = db.execute(stmt.order_by(Showtime.start_time.asc()).limit(limit)).scalars().all()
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
    """Tool `get_top_reviews`: lấy điểm đánh giá và nhận xét đã duyệt theo tên phim."""
    tokens = _tokenize(query)
    stmt = (
        select(Review)
        .join(Movie, Review.movie_id == Movie.id)
        .options(joinedload(Review.movie), joinedload(Review.user))
        .where(Review.status == "approved")
    )
    if tokens:
        stmt = stmt.where(
            and_(
                *[
                    or_(
                        func.lower(Movie.title).like(f"%{tok}%"),
                        func.lower(func.coalesce(Movie.original_title, "")).like(f"%{tok}%"),
                    )
                    for tok in tokens
                ]
            )
        )
    reviews = (
        db.execute(stmt.order_by(Review.helpful_count.desc(), Review.rating.desc()).limit(limit))
        .scalars()
        .all()
    )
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


def recommend_movies_tool(db: Session, query: str, limit: int = 5) -> list[dict[str, Any]]:
    """Tool `recommend_movies`: gợi ý phim đang chiếu / nổi bật theo điểm đánh giá hoặc thể loại."""
    q = (query or "").strip().lower()
    stmt = select(Movie).options(joinedload(Movie.genres)).where(Movie.status != "ended")

    # Kiểm tra xem query có nhắc đến thể loại nào không
    matched_genre = None
    if q:
        genres = db.execute(select(Genre)).scalars().all()
        for g in genres:
            if g.name.lower() in q or g.slug.lower() in q:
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
