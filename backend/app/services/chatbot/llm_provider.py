"""Khung Multi-Provider LLM + FAQ Cache giúp chống giới hạn token (Rate Limit/Quota).

Thứ tự ưu tiên xử lý ở Sprint 3:
1. Kiểm tra FAQ / Query Cache trong PostgreSQL (0 token).
2. Gọi Gemini API (Primary provider).
3. Fallback sang Groq API nếu Gemini hết quota hoặc lỗi tạm thời.
"""

from dataclasses import dataclass

from app.core.config import settings


@dataclass
class LLMResponse:
    """Cấu trúc phản hồi chuẩn hóa từ tầng LLM Provider."""

    reply: str
    provider: str
    cached: bool = False


async def generate_chat_reply(prompt: str) -> LLMResponse:
    """Khung điều phối gọi LLM (sẽ tích hợp HTTP client & tool calling ở Sprint 3)."""
    if settings.GEMINI_API_KEY:
        return LLMResponse(
            reply="[Stub] Đã sẵn sàng kết nối Gemini API + Tool Calling.",
            provider="gemini",
        )
    if settings.GROQ_API_KEY:
        return LLMResponse(
            reply="[Stub] Đã sẵn sàng kết nối Groq API dự phòng.",
            provider="groq",
        )
    return LLMResponse(
        reply="Chưa cấu hình GEMINI_API_KEY hoặc GROQ_API_KEY trong file .env.",
        provider="stub",
    )
