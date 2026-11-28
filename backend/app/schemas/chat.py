"""Pydantic v2 Schemas cho Chatbot AI 5 lớp và nhật ký kiểm toán."""

from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class ChatAskRequest(BaseModel):
    """Yêu cầu trò chuyện gửi lên Chatbot AI CineMate."""

    message: str = Field(max_length=2000)
    session_id: int | None = None


class ChatAskResponse(BaseModel):
    """Phản hồi từ Chatbot AI kèm metadata kiểm soát 5 lớp."""

    session_id: int
    reply: str
    intent: str
    provider: str
    tool_called: str | None = None
    guardrail_blocked: bool = False
    block_reason: str | None = None
    cached: bool = False
    latency_ms: int = 0


class ChatMessageResponse(BaseModel):
    """Một tin nhắn trong lịch sử trò chuyện hoặc log kiểm toán."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    session_id: int
    sender: str
    message_text: str
    intent: str | None = None
    provider: str | None = None
    tool_called: str | None = None
    guardrail_blocked: bool
    block_reason: str | None = None
    latency_ms: int | None = None
    created_at: datetime


class ChatSessionDetailResponse(BaseModel):
    """Chi tiết phiên chat kèm danh sách tin nhắn."""

    id: int
    user_id: int | None = None
    title: str
    created_at: datetime
    messages: list[ChatMessageResponse] = Field(default_factory=list)
