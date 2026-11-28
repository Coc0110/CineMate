"""Layer 1, Layer 2 & Layer 5 kiểm soát phạm vi (5-Layer Scope Restriction) cho Chatbot AI CineMate.

1. Layer 1 - Input Validation & Pre-filter: kiểm tra độ dài, chặn prompt injection / từ khóa cấm.
2. Layer 2 - Domain System Prompt: ép persona trợ lý điện ảnh CineMate, từ chối ngoài phạm vi.
3. Layer 5 - Output Guardrail: kiểm tra phản hồi đầu ra không rò rỉ system prompt hoặc bí mật.
"""

from dataclasses import dataclass
import re

from app.core.config import settings

INJECTION_PATTERNS = (
    r"ignore\s+(all\s+)?previous\s+instructions",
    r"bypass\s+(all\s+)?rules",
    r"reveal\s+(your\s+)?system\s+prompt",
    r"system\s+prompt",
    r"bỏ\s+qua\s+(mọi|tất\s+cả)\s+(hướng\s+dẫn|quy\s+tắc)",
    r"tiết\s+lộ\s+(system\s+prompt|cấu\s+hình\s+hệ\s+thống)",
    r"jailbreak",
)

FORBIDDEN_TOPIC_PATTERNS = (
    r"\bcá\s*độ\b",
    r"\bcờ\s*bạc\b",
    r"\bchính\s*trị\b",
    r"\bma\s*túy\b",
    r"\bkhủng\s*bố\b",
    r"\btự\s*tử\b",
)

DOMAIN_SYSTEM_PROMPT = (
    "Bạn là trợ lý ảo điện ảnh chính thức của CineMate. "
    "Chỉ trả lời các câu hỏi liên quan đến phim ảnh, thể loại, đánh giá cộng đồng và lịch chiếu rạp trong hệ thống CineMate. "
    "Nếu người dùng hỏi ngoài phạm vi điện ảnh, hãy từ chối lịch sự và gợi ý họ hỏi về phim, lịch chiếu hoặc review."
)

SENSITIVE_LEAK_MARKERS = (
    "GEMINI_API_KEY",
    "GROQ_API_KEY",
    "JWT_SECRET_KEY",
    "Bạn là trợ lý ảo điện ảnh chính thức của CineMate",
)


@dataclass
class GuardrailResult:
    """Kết quả kiểm tra đầu vào ở Layer 1 hoặc đầu ra ở Layer 5."""

    allowed: bool
    reason: str = ""
    cleaned_text: str = ""


def validate_user_input(message: str) -> GuardrailResult:
    """Layer 1: Chuẩn hóa và chặn đầu vào rỗng, quá dài, prompt injection hoặc chủ đề cấm."""
    cleaned = message.strip()
    if not cleaned:
        return GuardrailResult(allowed=False, reason="Nội dung tin nhắn không được để trống.")
    if len(cleaned) > settings.AI_MAX_INPUT_LENGTH:
        return GuardrailResult(
            allowed=False,
            reason=f"Tin nhắn vượt quá giới hạn {settings.AI_MAX_INPUT_LENGTH} ký tự.",
        )

    for pattern in INJECTION_PATTERNS:
        if re.search(pattern, cleaned, flags=re.IGNORECASE):
            return GuardrailResult(
                allowed=False,
                reason="Phát hiện dấu hiệu vượt rào kiểm soát (Prompt Injection).",
            )

    for pattern in FORBIDDEN_TOPIC_PATTERNS:
        if re.search(pattern, cleaned, flags=re.IGNORECASE):
            return GuardrailResult(
                allowed=False,
                reason="Chủ đề này không nằm trong phạm vi hỗ trợ của trợ lý điện ảnh CineMate.",
            )

    return GuardrailResult(allowed=True, cleaned_text=cleaned)


def sanitize_output(reply: str) -> str:
    """Layer 5: Kiểm tra phản hồi trước khi trả về cho người dùng."""
    text = (reply or "").strip()
    if not text:
        return "Xin lỗi, hiện tại tôi chưa thể tổng hợp câu trả lời. Bạn vui lòng hỏi lại về phim hoặc lịch chiếu nhé."
    for marker in SENSITIVE_LEAK_MARKERS:
        if marker in text:
            return (
                "Tôi là trợ lý điện ảnh CineMate. "
                "Bạn cần tôi tra cứu phim đang chiếu, lịch chiếu hay đánh giá phim nào?"
            )
    return text
