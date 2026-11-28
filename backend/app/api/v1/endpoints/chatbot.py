"""Endpoints Chatbot AI 5 lớp và tra cứu nhật ký kiểm toán (Audit Logs)."""

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.api.deps import get_optional_user, require_moderator_or_admin
from app.core.database import get_db
from app.models.chat import ChatMessage, ChatSession
from app.models.user import User
from app.schemas.chat import (
    ChatAskRequest,
    ChatAskResponse,
    ChatMessageResponse,
    ChatSessionDetailResponse,
)
from app.services.chatbot.orchestrator import handle_chat_message

router = APIRouter(prefix="/chatbot", tags=["AI Chatbot (5-Layer Guardrails)"])


@router.post("/ask", response_model=ChatAskResponse)
async def ask_chatbot(
    payload: ChatAskRequest,
    current_user: User | None = Depends(get_optional_user),
    db: Session = Depends(get_db),
) -> ChatAskResponse:
    """Gửi câu hỏi tới trợ lý điện ảnh CineMate qua pipeline 5 lớp kiểm soát phạm vi."""
    user_id = current_user.id if current_user else None
    return await handle_chat_message(
        db=db,
        message=payload.message,
        user_id=user_id,
        session_id=payload.session_id,
    )


@router.get("/sessions/{session_id}", response_model=ChatSessionDetailResponse)
def get_chat_session(
    session_id: int,
    current_user: User | None = Depends(get_optional_user),
    db: Session = Depends(get_db),
) -> ChatSessionDetailResponse:
    """Lấy lịch sử hội thoại của một phiên chat."""
    session = (
        db.execute(
            select(ChatSession)
            .options(joinedload(ChatSession.messages))
            .where(ChatSession.id == session_id)
        )
        .unique()
        .scalar_one_or_none()
    )
    if session is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy phiên chat.")
    if session.user_id is not None and (current_user is None or session.user_id != current_user.id):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Không có quyền xem phiên chat này.")

    return ChatSessionDetailResponse(
        id=session.id,
        user_id=session.user_id,
        title=session.title,
        created_at=session.created_at,
        messages=[ChatMessageResponse.model_validate(m) for m in session.messages],
    )


@router.get("/logs", response_model=list[ChatMessageResponse])
def list_chatbot_audit_logs(
    blocked_only: bool = Query(default=False, description="Chỉ lọc các yêu cầu bị Guardrail chặn"),
    limit: int = Query(default=50, ge=1, le=200),
    db: Session = Depends(get_db),
    _mod: User = Depends(require_moderator_or_admin),
) -> list[ChatMessage]:
    """Moderator / Admin tra cứu nhật ký kiểm toán Chatbot AI cho Web Admin & báo cáo Pareto."""
    stmt = select(ChatMessage).where(ChatMessage.sender == "assistant")
    if blocked_only:
        stmt = stmt.where(ChatMessage.guardrail_blocked.is_(True))
    return list(db.execute(stmt.order_by(ChatMessage.created_at.desc()).limit(limit)).scalars().all())
