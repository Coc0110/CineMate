"""Layer 3: Phân loại Intent & kiểm tra phạm vi điện ảnh (Scope Check)."""

from dataclasses import dataclass
from enum import StrEnum
import re
import unicodedata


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


def strip_accents(text: str) -> str:
    """Chuẩn hóa tiếng Việt về không dấu chữ thường để so khớp linh hoạt."""
    replaced = (text or "").replace("đ", "d").replace("Đ", "D")
    nfd = unicodedata.normalize("NFD", replaced)
    return "".join(ch for ch in nfd if unicodedata.category(ch) != "Mn").lower()


GREETING_KEYWORDS = ("xin chao", "chao ban", "hello", "hi ", "hey", "ban la ai", "giup gi")
SHOWTIME_KEYWORDS = (
    "lich chieu",
    "suat chieu",
    "may gio",
    "rap",
    "cgv",
    "lotte",
    "galaxy",
    "bhd",
    "beta",
    "cinestar",
    "gia ve",
    "chieu o dau",
)
RECOMMEND_KEYWORDS = (
    "goi y",
    "de xuat",
    "nen xem",
    "phim hay",
    "top phim",
    "the loai",
    "dang chieu",
    "sap chieu",
    "diem cao",
    "cao nhat",
    "noi bat",
)
REVIEW_KEYWORDS = ("danh gia", "review", "binh luan", "cham diem", "may sao", "hay khong", "co hay")
MOVIE_KEYWORDS = (
    "phim",
    "dao dien",
    "dien vien",
    "noi dung",
    "thoi luong",
    "dune",
    "mai",
    "lat mat",
    "mua do",
    "kung fu",
    "dao",
    "interstellar",
)

OUT_OF_SCOPE_KEYWORDS = (
    "thoi tiet",
    "gia vang",
    "chung khoan",
    "bitcoin",
    "viet code",
    "python",
    "javascript",
    "giai toan",
    "phuong trinh",
    "nau an",
    "cong thuc",
    "bong da",
    "xo so",
    "dat ve may bay",
)

STOP_WORDS_REGEX = re.compile(
    r"(?<!\w)(?:"
    r"cho\s+tôi|cho\s+toi|cho\s+mình|cho\s+minh|tôi|toi|mình|minh|bạn|ban|"
    r"muốn|muon|cần|can|hỏi|hoi|xem|tìm|tim|tra\s+cứu|tra\s+cuu|"
    r"hôm\s+nay|hom\s+nay|tối\s+nay|toi\s+nay|ngày\s+mai|ngay\s+mai|"
    r"lịch\s+chiếu|lich\s+chieu|suất\s+chiếu|suat\s+chieu|"
    r"đang\s+chiếu|dang\s+chieu|sắp\s+chiếu|sap\s+chieu|chiếu|chieu|"
    r"đánh\s+giá|danh\s+gia|review|gợi\s+ý|goi\s+y|đề\s+xuất|de\s+xuat|"
    r"điểm|diem|cao\s+nhất|cao\s+nhat|cao|nhất|nhat|"
    r"phim|rạp|rap|lịch|lich|suất|suat|cụm|cum|"
    r"của|cua|ở|o|tại|tai|nào|nao|gì|gi|có|co|còn|con|và|va|"
    r"hay|không|khong|về|ve|với|voi|cho|nhé|nhe|ạ|đi|di|bao\s+nhiêu|bao\s+nhieu"
    r")(?!\w)",
    flags=re.IGNORECASE,
)


def extract_search_keyword(message: str) -> str:
    """Trích xuất tên phim hoặc từ khóa cốt lõi từ câu hỏi tự nhiên."""
    cleaned = re.sub(r"[?!.,:;]+", " ", message).strip()
    # Chạy 2 lượt để dọn sạch các cụm stop-word nằm sát nhau
    stripped = STOP_WORDS_REGEX.sub(" ", cleaned)
    stripped = STOP_WORDS_REGEX.sub(" ", stripped)
    return re.sub(r"\s+", " ", stripped).strip()


def classify_intent(message: str) -> IntentAnalysis:
    """Layer 3: Xác định intent và từ chối câu hỏi ngoài phạm vi điện ảnh."""
    norm = f" {strip_accents(message).strip()} "

    # Kiểm tra rõ các từ khóa ngoài phạm vi nếu không đi kèm ngữ cảnh phim
    has_movie_context = any(k in norm for k in (*SHOWTIME_KEYWORDS, *RECOMMEND_KEYWORDS, *REVIEW_KEYWORDS, *MOVIE_KEYWORDS))
    if any(k in norm for k in OUT_OF_SCOPE_KEYWORDS) and not has_movie_context:
        return IntentAnalysis(
            intent=ChatIntent.OUT_OF_SCOPE,
            in_scope=False,
            reason="Câu hỏi nằm ngoài phạm vi phim ảnh, đánh giá và lịch chiếu của CineMate.",
        )

    if any(k in norm for k in GREETING_KEYWORDS) and not has_movie_context:
        return IntentAnalysis(intent=ChatIntent.GREETING, in_scope=True)

    keyword = extract_search_keyword(message)

    if any(k in norm for k in SHOWTIME_KEYWORDS):
        return IntentAnalysis(intent=ChatIntent.SHOWTIME_LOOKUP, in_scope=True, search_query=keyword)

    if any(k in norm for k in RECOMMEND_KEYWORDS):
        status_hint = "sap chieu" if "sap chieu" in norm else ("dang chieu" if ("dang chieu" in norm or "hom nay" in norm) else "")
        rec_query = f"{status_hint} {keyword}".strip()
        return IntentAnalysis(intent=ChatIntent.MOVIE_RECOMMENDATION, in_scope=True, search_query=rec_query)

    if any(k in norm for k in REVIEW_KEYWORDS):
        return IntentAnalysis(intent=ChatIntent.REVIEW_LOOKUP, in_scope=True, search_query=keyword)

    if any(k in norm for k in MOVIE_KEYWORDS):
        return IntentAnalysis(intent=ChatIntent.MOVIE_SEARCH, in_scope=True, search_query=keyword)

    return IntentAnalysis(
        intent=ChatIntent.OUT_OF_SCOPE,
        in_scope=False,
        reason="Tôi chỉ hỗ trợ thông tin về phim, đánh giá cộng đồng và lịch chiếu rạp trên CineMate.",
    )
