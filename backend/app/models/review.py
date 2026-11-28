"""ORM Models cho đánh giá phim (reviews), lượt hữu ích (review_votes) và helper đồng bộ."""

from datetime import datetime

from sqlalchemy import (
    Boolean,
    DateTime,
    ForeignKey,
    Integer,
    String,
    Text,
    UniqueConstraint,
    func,
    select,
)
from sqlalchemy.orm import Mapped, Session, mapped_column, relationship

from app.core.database import Base
from app.models.movie import Movie
from app.models.user import utcnow


class Review(Base):
    """Bảng reviews: bài đánh giá phim và trạng thái kiểm duyệt."""

    __tablename__ = "reviews"
    __table_args__ = (UniqueConstraint("movie_id", "user_id", name="uq_review_movie_user"),)

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    movie_id: Mapped[int] = mapped_column(
        ForeignKey("movies.id", ondelete="CASCADE"), nullable=False, index=True
    )
    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True
    )
    title: Mapped[str] = mapped_column(String(200), nullable=False)
    content: Mapped[str] = mapped_column(Text, nullable=False)
    rating: Mapped[int] = mapped_column(Integer, nullable=False)
    is_spoiler: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)
    status: Mapped[str] = mapped_column(String(20), nullable=False, default="approved", index=True)
    helpful_count: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    moderated_by: Mapped[int | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"), nullable=True
    )
    moderation_note: Mapped[str | None] = mapped_column(String(255), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False, default=utcnow)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, default=utcnow, onupdate=utcnow
    )

    movie: Mapped["Movie"] = relationship(back_populates="reviews")
    user: Mapped["User"] = relationship(back_populates="reviews", foreign_keys=[user_id])
    moderator: Mapped["User | None"] = relationship(foreign_keys=[moderated_by])
    votes: Mapped[list["ReviewVote"]] = relationship(
        back_populates="review", cascade="all, delete-orphan"
    )


class ReviewVote(Base):
    """Bảng review_votes: lượt bình chọn hữu ích của người dùng cho từng review."""

    __tablename__ = "review_votes"

    review_id: Mapped[int] = mapped_column(
        ForeignKey("reviews.id", ondelete="CASCADE"), primary_key=True
    )
    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), primary_key=True
    )
    is_helpful: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False, default=utcnow)

    review: Mapped["Review"] = relationship(back_populates="votes")


def recalculate_movie_rating(db: Session, movie_id: int) -> None:
    """Đồng bộ avg_rating và review_count trên Movie (dự phòng tương thích cả PostgreSQL & SQLite)."""
    avg_val, count_val = db.execute(
        select(func.avg(Review.rating), func.count(Review.id)).where(
            Review.movie_id == movie_id,
            Review.status == "approved",
        )
    ).one()
    movie = db.get(Movie, movie_id)
    if movie is not None:
        movie.avg_rating = round(float(avg_val), 2) if avg_val is not None else 0.0
        movie.review_count = int(count_val or 0)


def sync_review_helpful_count(db: Session, review_id: int) -> None:
    """Đồng bộ số lượt bình chọn hữu ích của một review."""
    count_val = db.execute(
        select(func.count(ReviewVote.user_id)).where(
            ReviewVote.review_id == review_id,
            ReviewVote.is_helpful.is_(True),
        )
    ).scalar_one()
    review = db.get(Review, review_id)
    if review is not None:
        review.helpful_count = int(count_val or 0)
