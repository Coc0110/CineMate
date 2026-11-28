"""ORM Models cho cụm rạp (cinemas), phòng chiếu (theaters) và lịch chiếu (showtimes)."""

from datetime import datetime

from sqlalchemy import Boolean, DateTime, Float, ForeignKey, Integer, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.user import utcnow


class Cinema(Base):
    """Bảng cinemas: cụm rạp chiếu phim."""

    __tablename__ = "cinemas"
    __table_args__ = (UniqueConstraint("name", "city", name="uq_cinema_name_city"),)

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    name: Mapped[str] = mapped_column(String(150), nullable=False)
    brand: Mapped[str] = mapped_column(String(80), nullable=False)
    address: Mapped[str] = mapped_column(String(255), nullable=False)
    city: Mapped[str] = mapped_column(String(80), nullable=False, index=True)
    latitude: Mapped[float | None] = mapped_column(Float, nullable=True)
    longitude: Mapped[float | None] = mapped_column(Float, nullable=True)
    phone: Mapped[str | None] = mapped_column(String(30), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False, default=utcnow)

    theaters: Mapped[list["Theater"]] = relationship(
        back_populates="cinema", cascade="all, delete-orphan"
    )


class Theater(Base):
    """Bảng theaters: phòng chiếu thuộc cụm rạp."""

    __tablename__ = "theaters"
    __table_args__ = (UniqueConstraint("cinema_id", "name", name="uq_theater_cinema_name"),)

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    cinema_id: Mapped[int] = mapped_column(
        ForeignKey("cinemas.id", ondelete="CASCADE"), nullable=False
    )
    name: Mapped[str] = mapped_column(String(80), nullable=False)
    hall_type: Mapped[str] = mapped_column(String(40), nullable=False, default="2D")
    seat_capacity: Mapped[int] = mapped_column(Integer, nullable=False, default=100)

    cinema: Mapped["Cinema"] = relationship(back_populates="theaters")
    showtimes: Mapped[list["Showtime"]] = relationship(
        back_populates="theater", cascade="all, delete-orphan"
    )


class Showtime(Base):
    """Bảng showtimes: suất chiếu phim theo phòng chiếu và khung giờ."""

    __tablename__ = "showtimes"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    movie_id: Mapped[int] = mapped_column(
        ForeignKey("movies.id", ondelete="CASCADE"), nullable=False, index=True
    )
    theater_id: Mapped[int] = mapped_column(
        ForeignKey("theaters.id", ondelete="CASCADE"), nullable=False, index=True
    )
    start_time: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False, index=True)
    end_time: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    price: Mapped[float] = mapped_column(Float, nullable=False)
    language_format: Mapped[str] = mapped_column(String(60), nullable=False, default="Phụ đề Việt")
    is_active: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False, default=utcnow)

    movie: Mapped["Movie"] = relationship(back_populates="showtimes")
    theater: Mapped["Theater"] = relationship(back_populates="showtimes")
