"""Bộ điều phối 5 lớp kiểm soát phạm vi & ghi nhật ký kiểm toán Chatbot AI CineMate."""

from time import perf_counter
from typing import Any

from sqlalchemy.orm import Session

from app.models.chat import ChatMessage, ChatSession
from app.schemas.chat import ChatAskResponse
from app.services.chatbot.guardrails import sanitize_output, validate_user_input
from app.services.chatbot.intent_classifier import ChatIntent, classify_intent
from app.services.chatbot.llm_provider import generate_chat_reply
from app.services.chatbot.tools import (
    get_reviews_tool,
    get_showtimes_tool,
    recommend_movies_tool,
    search_movies_tool,
)


def _get_or_create_session(db: Session, user_id: int | None, session_id: int | None) -> ChatSession:
    """Lấy phiên chat hiện có hoặc tạo phiên mới cho người dùng."""
    if session_id is not None:
        existing = db.get(ChatSession, session_id)
        if existing is not None and (existing.user_id is None or existing.user_id == user_id):
            return existing

    session = ChatSession(user_id=user_id, title="Trợ lý điện ảnh CineMate")
    db.add(session)
    db.flush()
    return session


async def handle_chat_message(
    db: Session,
    message: str,
    user_id: int | None = None,
    session_id: int | None = None,
) -> ChatAskResponse:
    """Thực thi đầy đủ pipeline 5 lớp và ghi log vào chat_messages."""
    started = perf_counter()
    session = _get_or_create_session(db, user_id=user_id, session_id=session_id)

    # Ghi nhận tin nhắn của người dùng
    raw_msg = message if message.strip() else "(empty)"
    user_msg = ChatMessage(
        session_id=session.id,
        sender="user",
        message_text=raw_msg,
    )
    db.add(user_msg)
    db.flush()

    # Layer 1: Input Validation & Guardrails
    guard = validate_user_input(message)
    if not guard.allowed:
        latency_ms = int((perf_counter() - started) * 1000)
        reply = (
            f"Yêu cầu không được xử lý: {guard.reason} "
            "Bạn hãy hỏi về phim đang chiếu, lịch chiếu rạp hoặc bài đánh giá trên CineMate nhé."
        )
        bot_msg = ChatMessage(
            session_id=session.id,
            sender="assistant",
            message_text=reply,
            intent="BLOCKED_INPUT",
            provider="guardrail",
            tool_called=None,
            guardrail_blocked=True,
            block_reason=guard.reason,
            latency_ms=latency_ms,
        )
        db.add(bot_msg)
        db.commit()
        return ChatAskResponse(
            session_id=session.id,
            reply=reply,
            intent="BLOCKED_INPUT",
            provider="guardrail",
            guardrail_blocked=True,
            block_reason=guard.reason,
            latency_ms=latency_ms,
        )

    # Layer 3: Intent Classification & Scope Check
    analysis = classify_intent(guard.cleaned_text)
    if not analysis.in_scope or analysis.intent == ChatIntent.OUT_OF_SCOPE:
        latency_ms = int((perf_counter() - started) * 1000)
        reply = (
            "Xin lỗi, tôi là trợ lý điện ảnh của CineMate nên chỉ hỗ trợ tra cứu phim, "
            "lịch chiếu rạp và đánh giá cộng đồng. Bạn muốn tìm phim hoặc suất chiếu nào?"
        )
        bot_msg = ChatMessage(
            session_id=session.id,
            sender="assistant",
            message_text=reply,
            intent=ChatIntent.OUT_OF_SCOPE.value,
            provider="guardrail",
            tool_called=None,
            guardrail_blocked=True,
            block_reason=analysis.reason,
            latency_ms=latency_ms,
        )
        db.add(bot_msg)
        db.commit()
        return ChatAskResponse(
            session_id=session.id,
            reply=reply,
            intent=ChatIntent.OUT_OF_SCOPE.value,
            provider="guardrail",
            guardrail_blocked=True,
            block_reason=analysis.reason,
            latency_ms=latency_ms,
        )

    # Layer 4: Database Tool Calling
    tool_called: str | None = None
    tool_data: list[dict[str, Any]] = []
    if analysis.intent == ChatIntent.SHOWTIME_LOOKUP:
        tool_called = "get_showtimes"
        tool_data = get_showtimes_tool(db, analysis.search_query)
    elif analysis.intent == ChatIntent.REVIEW_LOOKUP:
        tool_called = "get_top_reviews"
        tool_data = get_reviews_tool(db, analysis.search_query)
    elif analysis.intent == ChatIntent.MOVIE_RECOMMENDATION:
        tool_called = "recommend_movies"
        tool_data = recommend_movies_tool(db, analysis.search_query)
    elif analysis.intent == ChatIntent.MOVIE_SEARCH:
        tool_called = "search_movies"
        tool_data = search_movies_tool(db, analysis.search_query)

    # Layer 2 & Multi-Provider LLM + Cache
    llm_resp = await generate_chat_reply(
        guard.cleaned_text,
        intent=analysis.intent,
        tool_data=tool_data,
    )

    # Layer 5: Output Guardrail & Audit Logging
    safe_reply = sanitize_output(llm_resp.reply)
    latency_ms = int((perf_counter() - started) * 1000)

    bot_msg = ChatMessage(
        session_id=session.id,
        sender="assistant",
        message_text=safe_reply,
        intent=analysis.intent.value,
        provider=llm_resp.provider,
        tool_called=tool_called,
        guardrail_blocked=False,
        block_reason=None,
        latency_ms=latency_ms,
    )
    db.add(bot_msg)
    db.commit()

    return ChatAskResponse(
        session_id=session.id,
        reply=safe_reply,
        intent=analysis.intent.value,
        provider=llm_resp.provider,
        tool_called=tool_called,
        guardrail_blocked=False,
        cached=llm_resp.cached,
        latency_ms=latency_ms,
    )
