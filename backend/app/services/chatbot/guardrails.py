"""Khung 5 lớp kiểm soát phạm vi (5-Layer Scope Restriction) cho Chatbot AI CineMate.

1. Layer 1 - Input Validation & Pre-filter: kiểm tra độ dài, chặn prompt injection / chủ đề cấm, tra FAQ Cache.
2. Layer 2 - Domain System Prompt: ép persona trợ lý điện ảnh CineMate, từ chối ngoài phạm vi.
3. Layer 3 - Intent Classification & Scope Check: phân loại câu hỏi (phim, lịch chiếu, review, ngoài lề).
4. Layer 4 - Tool Calling vào PostgreSQL: search_movies, get_showtimes, get_top_reviews.
5. Layer 5 - Output Guardrail & Audit Logging: kiểm tra kết quả đầu ra và ghi log vào chat_messages.
"""

from dataclasses import dataclass
import re

from app.core.config import settings

INJECTION_PATTERNS = (
    r"ignore\s+(all\s+)?previous\s+instructions",
    r"bypass\s+rules",
    r"system\s+prompt",
)

DOMAIN_SYSTEM_PROMPT = (
    "Bạn là trợ lý ảo điện ảnh của CineMate. Chỉ trả lời các câu hỏi liên quan đến "
    "phim ảnh, thể loại, đánh giá cộng đồng và lịch chiếu rạp trong hệ thống CineMate. "
    "Nếu người dùng hỏi ngoài phạm vi điện ảnh, hãy từ chối lịch sự và gợi ý hỏi về phim hoặc lịch chiếu."
)


@dataclass
class GuardrailResult:
    """Kết quả kiểm tra đầu vào ở Layer 1."""

    allowed: bool
    reason: str = ""
    cleaned_text: str = ""


def validate_user_input(message: str) -> GuardrailResult:
    """Layer 1: Chuẩn hóa và chặn đầu vào rỗng, quá dài hoặc có dấu hiệu prompt injection."""
    cleaned = message.strip()
    if not cleaned:
        return GuardrailResult(allowed=False, reason="Nội dung tin nhắn không được để trống.")
    if len(cleaned) > settings.AI_MAX_INPUT_LENGTH:
        return GuardrailResult(
            allowed=False,
            reason=f"Tin nhắn vượt quá {settings.AI_MAX_INPUT_LENGTH} ký tự.",
        )
    for pattern in INJECTION_PATTERNS:
        if re.search(pattern, cleaned, flags=re.IGNORECASE):
            return GuardrailResult(
                allowed=False,
                reason="Yêu cầu không hợp lệ hoặc nằm ngoài phạm vi hỗ trợ của CineMate.",
            )
    return GuardrailResult(allowed=True, cleaned_text=cleaned)
