"""Layer 3: Phân loại Intent & kiểm tra phạm vi điện ảnh (Scope Check)."""

from dataclasses import dataclass
from enum import StrEnum
import re


class ChatIntent(StrEnum):
    """Các nhóm ý định hợp lệ và ngoài phạm vi của CineMate."""

    GREETING = "GREETING"
    MOVIE_SEARCH = "MOVIE_SEARCH"
    SHOWTIME_LOOKUP = "SHOWTIME_LOOKUP"
    REVIEW_LOOKUP = "REVIEW_LOOKUP"
    MOVIE_RECOMMENDATION = "MOVIE_RECOMMENDATION"
    OUT_OF_SCOPE = "OUT_OF_SCOPE"


@dataclass
class IntentAnalysis:
    """Kết quả phân loại intent và từ khóa trích xuất."""

    intent: ChatIntent
    in_scope: bool
    search_query: str = ""
    reason: str = ""


GREETING_KEYWORDS = ("xin chào", "chào bạn", "hello", "hi ", "hey", "bạn là ai", "giúp gì")
SHOWTIME_KEYWORDS = ("lịch chiếu", "suất chiếu", "mấy giờ", "rạp", "cgv", "lotte", "galaxy", "bhd", "giá vé", "chiếu ở đâu")
REVIEW_KEYWORDS = ("đánh giá", "review", "bình luận", "chấm điểm", "mấy sao", "hay không", "có hay")
RECOMMEND_KEYWORDS = ("gợi ý", "đề xuất", "nên xem", "phim hay", "top phim", "thể loại", "đang chiếu", "sắp chiếu")
MOVIE_KEYWORDS = ("phim", "đạo diễn", "diễn viên", "nội dung", "thời lượng", "dune", "mai", "lật mặt", "kung fu", "đào", "interstellar")

OUT_OF_SCOPE_KEYWORDS = (
    "thời tiết",
    "giá vàng",
    "chứng khoán",
    "bitcoin",
    "viết code",
    "python",
    "javascript",
    "giải toán",
    "phương trình",
    "nấu ăn",
    "công thức",
    "bóng đá",
    "xổ số",
    "đặt vé máy bay",
)

STOP_WORDS_REGEX = re.compile(
    r"\b(cho\s+tôi|cho\s+mình|hỏi|xem|tìm|tra\s+cứu|lịch\s+chiếu|suất\s+chiếu|đánh\s+giá|review|gợi\s+ý|đề\s+xuất|phim|rạp|chiếu|của|ở|tại|nào|có|hay|không|về|với|nhé|ạ|đi|bao\s+nhiêu)\b",
    flags=re.IGNORECASE,
)


def extract_search_keyword(message: str) -> str:
    """Trích xuất tên phim hoặc từ khóa cốt lõi từ câu hỏi tự nhiên."""
    cleaned = re.sub(r"[?!.,:;]+", " ", message).strip()
    stripped = STOP_WORDS_REGEX.sub(" ", cleaned)
    normalized = re.sub(r"\s+", " ", stripped).strip()
    return normalized or cleaned


def classify_intent(message: str) -> IntentAnalysis:
    """Layer 3: Xác định intent và từ chối câu hỏi ngoài phạm vi điện ảnh."""
    lower = f" {message.lower().strip()} "

    # Kiểm tra rõ các từ khóa ngoài phạm vi nếu không đi kèm ngữ cảnh phim
    has_movie_context = any(k in lower for k in (*SHOWTIME_KEYWORDS, *REVIEW_KEYWORDS, *RECOMMEND_KEYWORDS, *MOVIE_KEYWORDS))
    if any(k in lower for k in OUT_OF_SCOPE_KEYWORDS) and not has_movie_context:
        return IntentAnalysis(
            intent=ChatIntent.OUT_OF_SCOPE,
            in_scope=False,
            reason="Câu hỏi nằm ngoài phạm vi phim ảnh, đánh giá và lịch chiếu của CineMate.",
        )

    if any(k in lower for k in GREETING_KEYWORDS) and not has_movie_context:
        return IntentAnalysis(intent=ChatIntent.GREETING, in_scope=True)

    keyword = extract_search_keyword(message)

    if any(k in lower for k in SHOWTIME_KEYWORDS):
        return IntentAnalysis(intent=ChatIntent.SHOWTIME_LOOKUP, in_scope=True, search_query=keyword)

    if any(k in lower for k in REVIEW_KEYWORDS):
        return IntentAnalysis(intent=ChatIntent.REVIEW_LOOKUP, in_scope=True, search_query=keyword)

    if any(k in lower for k in RECOMMEND_KEYWORDS):
        return IntentAnalysis(intent=ChatIntent.MOVIE_RECOMMENDATION, in_scope=True, search_query=keyword)

    if any(k in lower for k in MOVIE_KEYWORDS):
        return IntentAnalysis(intent=ChatIntent.MOVIE_SEARCH, in_scope=True, search_query=keyword)

    return IntentAnalysis(
        intent=ChatIntent.OUT_OF_SCOPE,
        in_scope=False,
        reason="Tôi chỉ hỗ trợ thông tin về phim, đánh giá cộng đồng và lịch chiếu rạp trên CineMate.",
    )
