"""Tổng hợp router cho API v1 (/api/v1)."""

from fastapi import APIRouter

api_router = APIRouter()


@api_router.get("/health", tags=["System"])
def health_check() -> dict[str, str]:
    """Kiểm tra trạng thái hoạt động của CineMate API."""
    return {"status": "ok", "service": "cinemate-backend"}


# Các module router sẽ được gắn lần lượt theo Sprint 1 -> 3:
# api_router.include_router(auth_router, prefix="/auth", tags=["Auth"])
# api_router.include_router(movies_router, prefix="/movies", tags=["Movies"])
# api_router.include_router(showtimes_router, prefix="/showtimes", tags=["Showtimes"])
# api_router.include_router(reviews_router, prefix="/reviews", tags=["Reviews"])
# api_router.include_router(chatbot_router, prefix="/chatbot", tags=["Chatbot AI"])
# api_router.include_router(stats_router, prefix="/stats", tags=["Statistics"])
