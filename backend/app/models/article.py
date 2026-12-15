"""ORM Model cho tin tức, đánh giá chuyên sâu và khuyến mãi điện ảnh (articles)."""

from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.user import utcnow


class Article(Base):
    """Bảng articles: tin điện ảnh, góc nhìn chuyên gia, ưu đãi rạp và video."""

    __tablename__ = "articles"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    title: Mapped[str] = mapped_column(String(220), nullable=False)
    slug: Mapped[str] = mapped_column(
        String(240), unique=True, nullable=False, index=True
    )
    category: Mapped[str] = mapped_column(
        String(40), nullable=False, default="news", index=True
    )
    summary: Mapped[str] = mapped_column(Text, nullable=False, default="")
    content: Mapped[str] = mapped_column(Text, nullable=False, default="")
    cover_url: Mapped[str | None] = mapped_column(String(500), nullable=True)
    author_name: Mapped[str] = mapped_column(
        String(100), nullable=False, default="Ban biên tập CineMate"
    )
    movie_id: Mapped[int | None] = mapped_column(
        ForeignKey("movies.id", ondelete="SET NULL"), nullable=True
    )
    view_count: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    published_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, default=utcnow
    )

    movie: Mapped["Movie | None"] = relationship()
