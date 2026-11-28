"""Pydantic v2 Schemas cho báo cáo thống kê Dashboard Admin & MAN104."""

from pydantic import BaseModel


class StatsOverviewResponse(BaseModel):
    """Tổng quan số liệu hệ thống cho Admin Dashboard."""

    total_users: int
    total_movies: int
    now_showing_movies: int
    total_cinemas: int
    total_showtimes: int
    total_reviews: int
    approved_reviews: int
    pending_reviews: int
    total_chat_messages: int
    blocked_chat_messages: int


class TopMovieStatItem(BaseModel):
    """Thống kê từng phim nổi bật."""

    movie_id: int
    title: str
    status: str
    avg_rating: float
    review_count: int
    upcoming_showtimes: int
    watchlist_count: int


class RatingDistributionItem(BaseModel):
    """Phân bổ số sao 1..5 của từng bộ phim."""

    movie_id: int
    title: str
    star_5: int
    star_4: int
    star_3: int
    star_2: int
    star_1: int


class ChatbotAuditItem(BaseModel):
    """Thống kê nhật ký Chatbot theo intent và provider."""

    intent: str
    provider: str
    total_messages: int
    blocked_messages: int
    avg_latency_ms: float
