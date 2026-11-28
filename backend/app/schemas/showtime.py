"""Pydantic v2 Schemas cho cụm rạp (Cinemas), phòng chiếu (Theaters) và suất chiếu (Showtimes)."""

from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class CinemaCreateRequest(BaseModel):
    """Admin tạo cụm rạp mới."""

    name: str = Field(min_length=2, max_length=150)
    brand: str = Field(min_length=2, max_length=80)
    address: str = Field(min_length=5, max_length=255)
    city: str = Field(min_length=2, max_length=80)
    latitude: float | None = None
    longitude: float | None = None
    phone: str | None = None


class TheaterCreateRequest(BaseModel):
    """Admin tạo phòng chiếu trong cụm rạp."""

    cinema_id: int
    name: str = Field(min_length=2, max_length=80)
    hall_type: str = "2D"
    seat_capacity: int = Field(default=100, gt=0, le=1000)


class TheaterResponse(BaseModel):
    """Thông tin phòng chiếu."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    cinema_id: int
    name: str
    hall_type: str
    seat_capacity: int


class CinemaResponse(BaseModel):
    """Thông tin cụm rạp kèm danh sách phòng chiếu."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    brand: str
    address: str
    city: str
    latitude: float | None = None
    longitude: float | None = None
    phone: str | None = None
    theaters: list[TheaterResponse] = Field(default_factory=list)


class ShowtimeCreateRequest(BaseModel):
    """Admin tạo suất chiếu mới."""

    movie_id: int
    theater_id: int
    start_time: datetime
    end_time: datetime
    price: float = Field(ge=0)
    language_format: str = "Phụ đề Việt"


class ShowtimeResponse(BaseModel):
    """Thông tin suất chiếu hiển thị cho Mobile App & Admin Web."""

    id: int
    movie_id: int
    movie_title: str
    theater_id: int
    theater_name: str
    hall_type: str
    cinema_id: int
    cinema_name: str
    cinema_city: str
    start_time: datetime
    end_time: datetime
    price: float
    language_format: str
    is_active: bool
