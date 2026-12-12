"""Endpoints quản lý phim, thể loại và danh sách yêu thích (Watchlist)."""

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session, joinedload

from app.api.deps import get_current_user, require_admin
from app.core.database import get_db
from app.models.movie import Genre, Movie, Watchlist
from app.models.user import User
from app.schemas.movie import (
    GenreResponse,
    MovieCreateRequest,
    MovieListResponse,
    MovieResponse,
    MovieUpdateRequest,
)

router = APIRouter(tags=["Movies & Watchlist"])


def _get_movie_or_404(db: Session, movie_id: int) -> Movie:
    """Tìm phim kèm thể loại hoặc trả về 404."""
    movie = (
        db.execute(
            select(Movie).options(joinedload(Movie.genres)).where(Movie.id == movie_id)
        )
        .unique()
        .scalar_one_or_none()
    )
    if movie is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy phim.")
    return movie


@router.get("/genres", response_model=list[GenreResponse])
def list_genres(db: Session = Depends(get_db)) -> list[Genre]:
    """Lấy danh sách tất cả thể loại phim."""
    return list(db.execute(select(Genre).order_by(Genre.name.asc())).scalars().all())


@router.get("/movies", response_model=MovieListResponse)
def list_movies(
    search: str | None = Query(default=None, description="Tìm theo tên phim, đạo diễn, mô tả"),
    genre: str | None = Query(default=None, description="Lọc theo slug thể loại"),
    movie_status: str | None = Query(default=None, alias="status", description="coming_soon | now_showing | ended"),
    include_ended: bool = Query(default=False, description="Bao gồm phim đã ngừng chiếu"),
    sort_by: str = Query(default="rating", description="rating | latest | title"),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> MovieListResponse:
    """Danh sách phim hỗ trợ tìm kiếm, lọc theo thể loại/trạng thái và phân trang."""
    stmt = select(Movie).options(joinedload(Movie.genres))
    if search and search.strip():
        pattern = f"%{search.strip().lower()}%"
        stmt = stmt.where(
            or_(
                func.lower(Movie.title).like(pattern),
                func.lower(func.coalesce(Movie.original_title, "")).like(pattern),
                func.lower(Movie.director).like(pattern),
                func.lower(Movie.synopsis).like(pattern),
            )
        )
    if genre and genre.strip():
        stmt = stmt.join(Movie.genres).where(Genre.slug == genre.strip())
    if movie_status and movie_status.strip():
        stmt = stmt.where(Movie.status == movie_status.strip())
    elif not include_ended:
        stmt = stmt.where(Movie.status != "ended")

    all_matched = db.execute(stmt).unique().scalars().all()
    total = len(all_matched)

    if sort_by == "latest":
        all_matched.sort(key=lambda m: (m.release_date or m.created_at.date(), m.id), reverse=True)
    elif sort_by == "title":
        all_matched.sort(key=lambda m: m.title.lower())
    else:
        all_matched.sort(key=lambda m: (m.avg_rating, m.review_count, m.id), reverse=True)

    paginated = all_matched[offset : offset + limit]
    return MovieListResponse(total=total, items=[MovieResponse.model_validate(m) for m in paginated])


@router.get("/movies/{movie_id}", response_model=MovieResponse)
def get_movie_detail(movie_id: int, db: Session = Depends(get_db)) -> Movie:
    """Xem chi tiết một bộ phim."""
    return _get_movie_or_404(db, movie_id)


@router.post("/movies", response_model=MovieResponse, status_code=status.HTTP_201_CREATED)
def create_movie(
    payload: MovieCreateRequest,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> Movie:
    """Admin thêm phim mới vào hệ thống."""
    existing = db.execute(select(Movie).where(Movie.slug == payload.slug)).scalar_one_or_none()
    if existing is not None:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Slug phim đã tồn tại.")

    genres = []
    if payload.genre_ids:
        genres = list(db.execute(select(Genre).where(Genre.id.in_(payload.genre_ids))).scalars().all())

    movie_data = payload.model_dump(exclude={"genre_ids"})
    movie = Movie(**movie_data)
    movie.genres = genres
    db.add(movie)
    db.commit()
    return _get_movie_or_404(db, movie.id)


@router.patch("/movies/{movie_id}", response_model=MovieResponse)
def update_movie(
    movie_id: int,
    payload: MovieUpdateRequest,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> Movie:
    """Admin cập nhật thông tin phim."""
    movie = _get_movie_or_404(db, movie_id)
    updates = payload.model_dump(exclude_unset=True, exclude={"genre_ids"})
    for field, value in updates.items():
        setattr(movie, field, value)

    if payload.genre_ids is not None:
        movie.genres = list(
            db.execute(select(Genre).where(Genre.id.in_(payload.genre_ids))).scalars().all()
        )

    db.commit()
    return _get_movie_or_404(db, movie_id)


@router.delete("/movies/{movie_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_movie(
    movie_id: int,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> None:
    """Admin xóa phim khỏi hệ thống."""
    movie = _get_movie_or_404(db, movie_id)
    db.delete(movie)
    db.commit()


@router.get("/watchlist", response_model=list[MovieResponse])
def get_my_watchlist(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[Movie]:
    """Lấy danh sách phim muốn xem của người dùng hiện tại."""
    movies = (
        db.execute(
            select(Movie)
            .join(Watchlist, Watchlist.movie_id == Movie.id)
            .options(joinedload(Movie.genres))
            .where(Watchlist.user_id == current_user.id)
            .order_by(Watchlist.created_at.desc())
        )
        .unique()
        .scalars()
        .all()
    )
    return list(movies)


@router.post("/watchlist/{movie_id}", status_code=status.HTTP_201_CREATED)
def add_to_watchlist(
    movie_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict[str, str]:
    """Thêm phim vào Watchlist của người dùng."""
    _get_movie_or_404(db, movie_id)
    existing = db.execute(
        select(Watchlist).where(
            Watchlist.user_id == current_user.id,
            Watchlist.movie_id == movie_id,
        )
    ).scalar_one_or_none()
    if existing is None:
        db.add(Watchlist(user_id=current_user.id, movie_id=movie_id))
        db.commit()
    return {"message": "Đã thêm phim vào danh sách yêu thích."}


@router.delete("/watchlist/{movie_id}", status_code=status.HTTP_200_OK)
def remove_from_watchlist(
    movie_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict[str, str]:
    """Xóa phim khỏi Watchlist của người dùng."""
    item = db.execute(
        select(Watchlist).where(
            Watchlist.user_id == current_user.id,
            Watchlist.movie_id == movie_id,
        )
    ).scalar_one_or_none()
    if item is not None:
        db.delete(item)
        db.commit()
    return {"message": "Đã xóa phim khỏi danh sách yêu thích."}
