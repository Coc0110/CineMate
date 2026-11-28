"""Pydantic v2 Schemas cho đánh giá phim (Reviews), vote hữu ích và kiểm duyệt."""

from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class ReviewCreateRequest(BaseModel):
    """Người dùng gửi bài đánh giá phim."""

    title: str = Field(min_length=3, max_length=200)
    content: str = Field(min_length=10, max_length=4000)
    rating: int = Field(ge=1, le=5)
    is_spoiler: bool = False


class ReviewUpdateRequest(BaseModel):
    """Người dùng chỉnh sửa bài đánh giá của mình."""

    title: str | None = Field(default=None, min_length=3, max_length=200)
    content: str | None = Field(default=None, min_length=10, max_length=4000)
    rating: int | None = Field(default=None, ge=1, le=5)
    is_spoiler: bool | None = None


class ReviewModerationRequest(BaseModel):
    """Moderator / Admin duyệt hoặc từ chối bài đánh giá."""

    status: Literal["pending", "approved", "rejected"]
    moderation_note: str | None = Field(default=None, max_length=255)


class ReviewVoteRequest(BaseModel):
    """Bình chọn hữu ích cho bài đánh giá."""

    is_helpful: bool = True


class ReviewResponse(BaseModel):
    """Thông tin bài đánh giá trả về qua API."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    movie_id: int
    movie_title: str = ""
    user_id: int
    author_name: str = ""
    title: str
    content: str
    rating: int
    is_spoiler: bool
    status: str
    helpful_count: int
    moderation_note: str | None = None
    created_at: datetime
    updated_at: datetime
