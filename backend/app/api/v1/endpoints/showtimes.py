"""Endpoints quản lý cụm rạp, phòng chiếu và tra cứu lịch chiếu phim."""

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.api.deps import require_admin
from app.core.database import get_db
from app.models.cinema import Cinema, Showtime, Theater
from app.models.movie import Movie
from app.models.user import User
from app.schemas.showtime import (
    CinemaCreateRequest,
    CinemaResponse,
    ShowtimeCreateRequest,
    ShowtimeResponse,
    TheaterCreateRequest,
    TheaterResponse,
)

router = APIRouter(tags=["Cinemas & Showtimes"])


def _to_showtime_response(st: Showtime) -> ShowtimeResponse:
    """Chuẩn hóa thông tin suất chiếu trả về cho Mobile & Admin Web."""
    return ShowtimeResponse(
        id=st.id,
        movie_id=st.movie_id,
        movie_title=st.movie.title,
        theater_id=st.theater_id,
        theater_name=st.theater.name,
        hall_type=st.theater.hall_type,
        cinema_id=st.theater.cinema.id,
        cinema_name=st.theater.cinema.name,
        cinema_city=st.theater.cinema.city,
        start_time=st.start_time,
        end_time=st.end_time,
        price=float(st.price),
        language_format=st.language_format,
        is_active=st.is_active,
    )


@router.get("/cinemas", response_model=list[CinemaResponse])
def list_cinemas(
    city: str | None = Query(default=None),
    db: Session = Depends(get_db),
) -> list[Cinema]:
    """Lấy danh sách cụm rạp kèm các phòng chiếu."""
    stmt = select(Cinema).options(joinedload(Cinema.theaters))
    if city and city.strip():
        stmt = stmt.where(Cinema.city.ilike(f"%{city.strip()}%"))
    return list(db.execute(stmt.order_by(Cinema.name.asc())).unique().scalars().all())


@router.post("/cinemas", response_model=CinemaResponse, status_code=status.HTTP_201_CREATED)
def create_cinema(
    payload: CinemaCreateRequest,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> Cinema:
    """Admin thêm cụm rạp mới."""
    existing = db.execute(
        select(Cinema).where(Cinema.name == payload.name, Cinema.city == payload.city)
    ).scalar_one_or_none()
    if existing is not None:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Cụm rạp đã tồn tại tại thành phố này.")

    cinema = Cinema(**payload.model_dump())
    db.add(cinema)
    db.commit()
    return (
        db.execute(select(Cinema).options(joinedload(Cinema.theaters)).where(Cinema.id == cinema.id))
        .unique()
        .scalar_one()
    )


@router.post("/theaters", response_model=TheaterResponse, status_code=status.HTTP_201_CREATED)
def create_theater(
    payload: TheaterCreateRequest,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> Theater:
    """Admin thêm phòng chiếu thuộc cụm rạp."""
    if db.get(Cinema, payload.cinema_id) is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy cụm rạp.")

    theater = Theater(**payload.model_dump())
    db.add(theater)
    db.commit()
    db.refresh(theater)
    return theater


@router.get("/showtimes", response_model=list[ShowtimeResponse])
def list_showtimes(
    movie_id: int | None = Query(default=None),
    cinema_id: int | None = Query(default=None),
    city: str | None = Query(default=None),
    active_only: bool = Query(default=True),
    db: Session = Depends(get_db),
) -> list[ShowtimeResponse]:
    """Tra cứu lịch chiếu theo phim, rạp hoặc thành phố."""
    stmt = (
        select(Showtime)
        .join(Theater, Showtime.theater_id == Theater.id)
        .join(Cinema, Theater.cinema_id == Cinema.id)
        .options(
            joinedload(Showtime.movie),
            joinedload(Showtime.theater).joinedload(Theater.cinema),
        )
    )
    if active_only:
        stmt = stmt.where(Showtime.is_active.is_(True))
    if movie_id is not None:
        stmt = stmt.where(Showtime.movie_id == movie_id)
    if cinema_id is not None:
        stmt = stmt.where(Cinema.id == cinema_id)
    if city and city.strip():
        stmt = stmt.where(Cinema.city.ilike(f"%{city.strip()}%"))

    rows = db.execute(stmt.order_by(Showtime.start_time.asc())).scalars().all()
    return [_to_showtime_response(st) for st in rows]


@router.post("/showtimes", response_model=ShowtimeResponse, status_code=status.HTTP_201_CREATED)
def create_showtime(
    payload: ShowtimeCreateRequest,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> ShowtimeResponse:
    """Admin tạo suất chiếu mới."""
    if db.get(Movie, payload.movie_id) is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy phim.")
    if db.get(Theater, payload.theater_id) is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy phòng chiếu.")
    if payload.end_time <= payload.start_time:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Thời gian kết thúc phải sau thời gian bắt đầu.",
        )

    showtime = Showtime(**payload.model_dump())
    db.add(showtime)
    db.commit()

    loaded = (
        db.execute(
            select(Showtime)
            .options(
                joinedload(Showtime.movie),
                joinedload(Showtime.theater).joinedload(Theater.cinema),
            )
            .where(Showtime.id == showtime.id)
        )
        .scalar_one()
    )
    return _to_showtime_response(loaded)


@router.delete("/showtimes/{showtime_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_showtime(
    showtime_id: int,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> None:
    """Admin xóa suất chiếu."""
    showtime = db.get(Showtime, showtime_id)
    if showtime is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy suất chiếu.")
    db.delete(showtime)
    db.commit()
