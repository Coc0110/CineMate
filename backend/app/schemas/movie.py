"""Pydantic v2 Schemas cho thể loại (Genres), phim (Movies) và Watchlist."""

from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class GenreResponse(BaseModel):
    """Thông tin thể loại phim."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    slug: str
    description: str = ""


class MovieCreateRequest(BaseModel):
    """Admin tạo mới phim."""

    title: str = Field(min_length=1, max_length=255)
    original_title: str | None = Field(default=None, max_length=255)
    slug: str = Field(min_length=1, max_length=255)
    synopsis: str = ""
    director: str = ""
    cast_members: str = ""
    duration_minutes: int = Field(gt=0, le=600)
    release_date: date | None = None
    poster_url: str | None = None
    trailer_url: str | None = None
    age_rating: str = "P"
    status: Literal["coming_soon", "now_showing", "ended"] = "now_showing"
    genre_ids: list[int] = Field(default_factory=list)


class MovieUpdateRequest(BaseModel):
    """Admin cập nhật thông tin phim."""

    title: str | None = Field(default=None, min_length=1, max_length=255)
    original_title: str | None = None
    synopsis: str | None = None
    director: str | None = None
    cast_members: str | None = None
    duration_minutes: int | None = Field(default=None, gt=0, le=600)
    release_date: date | None = None
    poster_url: str | None = None
    trailer_url: str | None = None
    age_rating: str | None = None
    status: Literal["coming_soon", "now_showing", "ended"] | None = None
    genre_ids: list[int] | None = None


class MovieResponse(BaseModel):
    """Thông tin chi tiết bộ phim."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    original_title: str | None = None
    slug: str
    synopsis: str
    director: str
    cast_members: str
    duration_minutes: int
    release_date: date | None = None
    poster_url: str | None = None
    trailer_url: str | None = None
    age_rating: str
    status: str
    avg_rating: float
    review_count: int
    genres: list[GenreResponse] = Field(default_factory=list)
    created_at: datetime


class MovieListResponse(BaseModel):
    """Danh sách phim kèm tổng số bản ghi hỗ trợ phân trang."""

    total: int
    items: list[MovieResponse]
