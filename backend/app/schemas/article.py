"""Pydantic v2 Schemas cho Tin tức, Đánh giá chuyên sâu và Khuyến mãi."""

from datetime import datetime

from pydantic import BaseModel, ConfigDict


class ArticleOut(BaseModel):
    """Thông tin chi tiết một bài viết điện ảnh."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    slug: str
    category: str
    summary: str
    content: str
    cover_url: str | None = None
    author_name: str
    movie_id: int | None = None
    view_count: int
    published_at: datetime


class ArticleListOut(BaseModel):
    """Danh sách bài viết có tổng số bản ghi."""

    total: int
    items: list[ArticleOut]
