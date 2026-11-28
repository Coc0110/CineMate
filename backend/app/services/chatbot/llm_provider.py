"""Multi-Provider LLM + FAQ Cache + Bộ tổng hợp câu trả lời dựa trên Tool Data."""

from dataclasses import dataclass
import json
from typing import Any

import httpx

from app.core.config import settings
from app.services.chatbot.guardrails import DOMAIN_SYSTEM_PROMPT
from app.services.chatbot.intent_classifier import ChatIntent


@dataclass
class LLMResponse:
    """Cấu trúc phản hồi chuẩn hóa từ tầng LLM Provider."""

    reply: str
    provider: str
    cached: bool = False


_FAQ_CACHE: dict[str, str] = {}


def _synthesize_grounded_reply(intent: ChatIntent, tool_data: list[dict[str, Any]]) -> str:
    """Tạo câu trả lời chính xác dựa 100% trên dữ liệu thật từ Database (0 hallucination)."""
    if intent == ChatIntent.GREETING:
        return (
            "Xin chào! Tôi là trợ lý điện ảnh CineMate. "
            "Tôi có thể giúp bạn tìm phim đang chiếu, tra cứu lịch chiếu rạp, xem đánh giá cộng đồng và gợi ý phim hay."
        )

    if intent == ChatIntent.SHOWTIME_LOOKUP:
        if not tool_data:
            return "Hiện chưa tìm thấy suất chiếu phù hợp với yêu cầu của bạn. Bạn thử nhập tên phim hoặc cụm rạp khác nhé."
        lines = ["Lịch chiếu hiện có trên hệ thống CineMate:"]
        for item in tool_data:
            lines.append(
                f"- {item['movie_title']} tại {item['cinema_name']} ({item['theater_name']} - {item['city']}): "
                f"{item['start_time']} | {item['language_format']} | Giá vé {item['price']:,}đ"
            )
        return "\n".join(lines)

    if intent == ChatIntent.REVIEW_LOOKUP:
        if not tool_data:
            return "Hiện chưa có bài đánh giá nào đã duyệt cho phim bạn tìm. Bạn có thể là người đầu tiên viết review trên CineMate!"
        lines = ["Tổng hợp đánh giá từ cộng đồng CineMate:"]
        for item in tool_data:
            lines.append(
                f"- {item['movie_title']} (TB {item['avg_rating']}/5): \"{item['title']}\" "
                f"({item['rating']}★ bởi {item['author']}) — {item['content']}"
            )
        return "\n".join(lines)

    if intent in (ChatIntent.MOVIE_SEARCH, ChatIntent.MOVIE_RECOMMENDATION):
        if not tool_data:
            return "Chưa tìm thấy phim khớp với từ khóa của bạn trong cơ sở dữ liệu CineMate."
        header = (
            "Gợi ý những bộ phim nổi bật dành cho bạn:"
            if intent == ChatIntent.MOVIE_RECOMMENDATION
            else "Thông tin phim tìm thấy trên CineMate:"
        )
        lines = [header]
        for item in tool_data:
            genres = ", ".join(item.get("genres") or []) or "Đang cập nhật"
            lines.append(
                f"- {item['title']} | Thể loại: {genres} | Điểm TB: {item['avg_rating']}/5 "
                f"({item['review_count']} lượt đánh giá) | Trạng thái: {item['status']}"
            )
        return "\n".join(lines)

    return "Tôi chỉ hỗ trợ các câu hỏi về phim ảnh, lịch chiếu và đánh giá cộng đồng trên CineMate."


async def _call_gemini(prompt: str, context_json: str) -> str | None:
    """Gọi Gemini API (Primary LLM Provider)."""
    if not settings.GEMINI_API_KEY:
        return None
    url = (
        f"https://generativelanguage.googleapis.com/v1beta/models/"
        f"{settings.GEMINI_MODEL}:generateContent?key={settings.GEMINI_API_KEY}"
    )
    payload = {
        "systemInstruction": {"parts": [{"text": DOMAIN_SYSTEM_PROMPT}]},
        "contents": [
            {
                "parts": [
                    {
                        "text": (
                            f"Câu hỏi người dùng: {prompt}\n"
                            f"Dữ liệu thật từ CineMate DB (chỉ trả lời dựa trên dữ liệu này):\n{context_json}"
                        )
                    }
                ]
            }
        ],
        "generationConfig": {"temperature": 0.3, "maxOutputTokens": 400},
    }
    try:
        async with httpx.AsyncClient(timeout=12.0) as client:
            resp = await client.post(url, json=payload)
            if resp.status_code == 200:
                data = resp.json()
                candidates = data.get("candidates") or []
                if candidates:
                    parts = candidates[0].get("content", {}).get("parts", [])
                    if parts and parts[0].get("text"):
                        return str(parts[0]["text"]).strip()
    except httpx.HTTPError:
        return None
    return None


async def _call_groq(prompt: str, context_json: str) -> str | None:
    """Gọi Groq OpenAI-compatible API làm Fallback khi Gemini lỗi hoặc hết quota."""
    if not settings.GROQ_API_KEY:
        return None
    url = "https://api.groq.com/openai/v1/chat/completions"
    headers = {"Authorization": f"Bearer {settings.GROQ_API_KEY}"}
    payload = {
        "model": settings.GROQ_MODEL,
        "messages": [
            {"role": "system", "content": DOMAIN_SYSTEM_PROMPT},
            {
                "role": "user",
                "content": (
                    f"Câu hỏi: {prompt}\n"
                    f"Dữ liệu thật từ CineMate DB:\n{context_json}"
                ),
            },
        ],
        "temperature": 0.3,
        "max_tokens": 400,
    }
    try:
        async with httpx.AsyncClient(timeout=12.0) as client:
            resp = await client.post(url, headers=headers, json=payload)
            if resp.status_code == 200:
                data = resp.json()
                choices = data.get("choices") or []
                if choices:
                    content = choices[0].get("message", {}).get("content")
                    if content:
                        return str(content).strip()
    except httpx.HTTPError:
        return None
    return None


async def generate_chat_reply(
    prompt: str,
    intent: ChatIntent = ChatIntent.GREETING,
    tool_data: list[dict[str, Any]] | None = None,
) -> LLMResponse:
    """Điều phối: FAQ Cache -> Gemini -> Groq fallback -> DB Grounded Synthesizer."""
    cache_key = f"{intent.value}:{prompt.strip().lower()}"
    if settings.AI_CACHE_ENABLED and cache_key in _FAQ_CACHE:
        return LLMResponse(reply=_FAQ_CACHE[cache_key], provider="cache", cached=True)

    context_json = json.dumps(tool_data or [], ensure_ascii=False, indent=2)

    if intent != ChatIntent.GREETING:
        gemini_reply = await _call_gemini(prompt, context_json)
        if gemini_reply:
            if settings.AI_CACHE_ENABLED:
                _FAQ_CACHE[cache_key] = gemini_reply
            return LLMResponse(reply=gemini_reply, provider="gemini", cached=False)

        groq_reply = await _call_groq(prompt, context_json)
        if groq_reply:
            if settings.AI_CACHE_ENABLED:
                _FAQ_CACHE[cache_key] = groq_reply
            return LLMResponse(reply=groq_reply, provider="groq", cached=False)

    synthesized = _synthesize_grounded_reply(intent, tool_data or [])
    if settings.AI_CACHE_ENABLED and len(_FAQ_CACHE) < 200:
        _FAQ_CACHE[cache_key] = synthesized
    return LLMResponse(reply=synthesized, provider="db_assistant", cached=False)


def clear_chat_cache() -> None:
    """Xóa cache phục vụ kiểm thử hoặc khi cập nhật dữ liệu."""
    _FAQ_CACHE.clear()
