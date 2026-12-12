"""Router tổng hợp cho toàn bộ API v1 của CineMate."""

from fastapi import APIRouter

from app.api.v1.endpoints import (
    articles,
    auth,
    bookings,
    chatbot,
    movies,
    reviews,
    showtimes,
    stats,
)

api_router = APIRouter()


@api_router.get("/health", tags=["System"])
def health_check() -> dict[str, str]:
    """Kiểm tra trạng thái hoạt động của dịch vụ backend."""
    return {"status": "ok", "service": "cinemate-backend"}


api_router.include_router(auth.router)
api_router.include_router(movies.router)
api_router.include_router(showtimes.router)
api_router.include_router(bookings.router)
api_router.include_router(articles.router)
api_router.include_router(reviews.router)
api_router.include_router(chatbot.router)
api_router.include_router(stats.router)
