"""Endpoints báo cáo thống kê cho Admin Dashboard & kiểm thử MAN104."""

from collections import defaultdict

from fastapi import APIRouter, Depends, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.api.deps import require_moderator_or_admin
from app.core.database import get_db
from app.models.chat import ChatMessage
from app.models.cinema import Cinema, Showtime
from app.models.movie import Movie, Watchlist
from app.models.review import Review
from app.models.user import User
from app.schemas.stats import (
    ChatbotAuditItem,
    RatingDistributionItem,
    StatsOverviewResponse,
    TopMovieStatItem,
)

router = APIRouter(prefix="/stats", tags=["Admin Statistics & Reporting"])


@router.get("/overview", response_model=StatsOverviewResponse)
def get_stats_overview(
    db: Session = Depends(get_db),
    _staff: User = Depends(require_moderator_or_admin),
) -> StatsOverviewResponse:
    """Tổng hợp số liệu toàn hệ thống cho trang Dashboard Admin."""
    return StatsOverviewResponse(
        total_users=db.execute(select(func.count(User.id))).scalar_one(),
        total_movies=db.execute(select(func.count(Movie.id))).scalar_one(),
        now_showing_movies=db.execute(
            select(func.count(Movie.id)).where(Movie.status == "now_showing")
        ).scalar_one(),
        total_cinemas=db.execute(select(func.count(Cinema.id))).scalar_one(),
        total_showtimes=db.execute(select(func.count(Showtime.id))).scalar_one(),
        total_reviews=db.execute(select(func.count(Review.id))).scalar_one(),
        approved_reviews=db.execute(
            select(func.count(Review.id)).where(Review.status == "approved")
        ).scalar_one(),
        pending_reviews=db.execute(
            select(func.count(Review.id)).where(Review.status == "pending")
        ).scalar_one(),
        total_chat_messages=db.execute(
            select(func.count(ChatMessage.id)).where(ChatMessage.sender == "assistant")
        ).scalar_one(),
        blocked_chat_messages=db.execute(
            select(func.count(ChatMessage.id)).where(
                ChatMessage.sender == "assistant",
                ChatMessage.guardrail_blocked.is_(True),
            )
        ).scalar_one(),
    )


@router.get("/top-movies", response_model=list[TopMovieStatItem])
def get_top_movies_stats(
    limit: int = Query(default=10, ge=1, le=50),
    db: Session = Depends(get_db),
    _staff: User = Depends(require_moderator_or_admin),
) -> list[TopMovieStatItem]:
    """Thống kê Top phim (tương đương mv_top_movies_stats trong PostgreSQL)."""
    movies = (
        db.execute(
            select(Movie)
            .order_by(Movie.avg_rating.desc(), Movie.review_count.desc())
            .limit(limit)
        )
        .scalars()
        .all()
    )
    results: list[TopMovieStatItem] = []
    for m in movies:
        showtime_cnt = db.execute(
            select(func.count(Showtime.id)).where(
                Showtime.movie_id == m.id, Showtime.is_active.is_(True)
            )
        ).scalar_one()
        watchlist_cnt = db.execute(
            select(func.count(Watchlist.user_id)).where(Watchlist.movie_id == m.id)
        ).scalar_one()
        results.append(
            TopMovieStatItem(
                movie_id=m.id,
                title=m.title,
                status=m.status,
                avg_rating=round(float(m.avg_rating), 2),
                review_count=m.review_count,
                upcoming_showtimes=int(showtime_cnt or 0),
                watchlist_count=int(watchlist_cnt or 0),
            )
        )
    return results


@router.get("/rating-distribution", response_model=list[RatingDistributionItem])
def get_rating_distribution(
    db: Session = Depends(get_db),
    _staff: User = Depends(require_moderator_or_admin),
) -> list[RatingDistributionItem]:
    """Phân bổ số sao (1..5 sao) theo từng bộ phim (tương đương mv_rating_distribution)."""
    movies = db.execute(select(Movie).order_by(Movie.id.asc())).scalars().all()
    approved_reviews = db.execute(select(Review).where(Review.status == "approved")).scalars().all()

    counts: dict[int, dict[int, int]] = defaultdict(lambda: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0})
    for rev in approved_reviews:
        if 1 <= rev.rating <= 5:
            counts[rev.movie_id][rev.rating] += 1

    return [
        RatingDistributionItem(
            movie_id=m.id,
            title=m.title,
            star_5=counts[m.id][5],
            star_4=counts[m.id][4],
            star_3=counts[m.id][3],
            star_2=counts[m.id][2],
            star_1=counts[m.id][1],
        )
        for m in movies
    ]


@router.get("/chatbot-audit", response_model=list[ChatbotAuditItem])
def get_chatbot_audit_stats(
    db: Session = Depends(get_db),
    _staff: User = Depends(require_moderator_or_admin),
) -> list[ChatbotAuditItem]:
    """Thống kê Chatbot AI theo Intent & Provider (tương đương mv_chatbot_audit_daily)."""
    rows = db.execute(
        select(ChatMessage).where(ChatMessage.sender == "assistant")
    ).scalars().all()

    grouped: dict[tuple[str, str], dict[str, float]] = {}
    for msg in rows:
        key = (msg.intent or "UNKNOWN", msg.provider or "none")
        bucket = grouped.setdefault(key, {"total": 0, "blocked": 0, "latency_sum": 0})
        bucket["total"] += 1
        if msg.guardrail_blocked:
            bucket["blocked"] += 1
        bucket["latency_sum"] += float(msg.latency_ms or 0)

    return [
        ChatbotAuditItem(
            intent=intent,
            provider=provider,
            total_messages=int(data["total"]),
            blocked_messages=int(data["blocked"]),
            avg_latency_ms=round(data["latency_sum"] / data["total"], 2) if data["total"] else 0.0,
        )
        for (intent, provider), data in sorted(grouped.items())
    ]
