"""Endpoints quản lý đánh giá phim, vote hữu ích và kiểm duyệt (Moderator/Admin)."""

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.api.deps import get_current_user, require_moderator_or_admin
from app.core.database import get_db
from app.core.security import UserRole
from app.models.movie import Movie
from app.models.review import (
    Review,
    ReviewVote,
    recalculate_movie_rating,
    sync_review_helpful_count,
)
from app.models.user import User
from app.schemas.review import (
    ReviewCreateRequest,
    ReviewModerationRequest,
    ReviewResponse,
    ReviewUpdateRequest,
    ReviewVoteRequest,
)

router = APIRouter(tags=["Reviews & Moderation"])


def _to_review_response(review: Review) -> ReviewResponse:
    """Chuyển ORM Review thành ReviewResponse."""
    return ReviewResponse(
        id=review.id,
        movie_id=review.movie_id,
        movie_title=review.movie.title if review.movie else "",
        user_id=review.user_id,
        author_name=review.user.full_name if review.user else "",
        title=review.title,
        content=review.content,
        rating=review.rating,
        is_spoiler=review.is_spoiler,
        status=review.status,
        helpful_count=review.helpful_count,
        moderation_note=review.moderation_note,
        created_at=review.created_at,
        updated_at=review.updated_at,
    )


def _get_loaded_review(db: Session, review_id: int) -> Review:
    """Lấy bài đánh giá kèm thông tin phim và tác giả hoặc trả về 404."""
    review = (
        db.execute(
            select(Review)
            .options(joinedload(Review.movie), joinedload(Review.user))
            .where(Review.id == review_id)
        )
        .scalar_one_or_none()
    )
    if review is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy bài đánh giá.")
    return review


@router.get("/movies/{movie_id}/reviews", response_model=list[ReviewResponse])
def list_movie_reviews(
    movie_id: int,
    include_unapproved: bool = Query(default=False),
    db: Session = Depends(get_db),
) -> list[ReviewResponse]:
    """Lấy danh sách bài đánh giá của một bộ phim."""
    if db.get(Movie, movie_id) is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy phim.")

    stmt = (
        select(Review)
        .options(joinedload(Review.movie), joinedload(Review.user))
        .where(Review.movie_id == movie_id)
    )
    if not include_unapproved:
        stmt = stmt.where(Review.status == "approved")

    rows = db.execute(stmt.order_by(Review.helpful_count.desc(), Review.created_at.desc())).scalars().all()
    return [_to_review_response(r) for r in rows]


@router.post("/movies/{movie_id}/reviews", response_model=ReviewResponse, status_code=status.HTTP_201_CREATED)
def create_review(
    movie_id: int,
    payload: ReviewCreateRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ReviewResponse:
    """Người dùng đăng bài đánh giá mới và tự động tính lại điểm trung bình của phim."""
    movie = db.get(Movie, movie_id)
    if movie is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy phim.")
    if movie.status == "coming_soon":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Phim chưa khởi chiếu, chưa thể gửi đánh giá.",
        )

    existing = db.execute(
        select(Review).where(Review.movie_id == movie_id, Review.user_id == current_user.id)
    ).scalar_one_or_none()
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Bạn đã đánh giá phim này rồi. Vui lòng cập nhật bài đánh giá hiện có.",
        )

    review = Review(
        movie_id=movie_id,
        user_id=current_user.id,
        title=payload.title.strip(),
        content=payload.content.strip(),
        rating=payload.rating,
        is_spoiler=payload.is_spoiler,
        status="approved",
    )
    db.add(review)
    db.flush()
    recalculate_movie_rating(db, movie_id)
    db.commit()
    return _to_review_response(_get_loaded_review(db, review.id))


@router.patch("/reviews/{review_id}", response_model=ReviewResponse)
def update_own_review(
    review_id: int,
    payload: ReviewUpdateRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ReviewResponse:
    """Chủ bài viết hoặc Admin chỉnh sửa nội dung / số sao đánh giá."""
    review = _get_loaded_review(db, review_id)
    is_admin = current_user.role and current_user.role.name == UserRole.ADMIN.value
    if review.user_id != current_user.id and not is_admin:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Bạn chỉ có thể sửa bài đánh giá của chính mình.",
        )

    updates = payload.model_dump(exclude_unset=True)
    for field, value in updates.items():
        setattr(review, field, value.strip() if isinstance(value, str) else value)

    db.flush()
    recalculate_movie_rating(db, review.movie_id)
    db.commit()
    return _to_review_response(_get_loaded_review(db, review_id))


@router.delete("/reviews/{review_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_review(
    review_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> None:
    """Xóa bài đánh giá (tác giả, Moderator hoặc Admin)."""
    review = _get_loaded_review(db, review_id)
    role_name = current_user.role.name if current_user.role else ""
    if review.user_id != current_user.id and role_name not in (UserRole.MODERATOR.value, UserRole.ADMIN.value):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Không có quyền xóa bài đánh giá này.")

    movie_id = review.movie_id
    db.delete(review)
    db.flush()
    recalculate_movie_rating(db, movie_id)
    db.commit()


@router.post("/reviews/{review_id}/vote", response_model=ReviewResponse)
def vote_review_helpful(
    review_id: int,
    payload: ReviewVoteRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ReviewResponse:
    """Bình chọn hữu ích cho bài đánh giá."""
    _get_loaded_review(db, review_id)
    vote = db.execute(
        select(ReviewVote).where(
            ReviewVote.review_id == review_id,
            ReviewVote.user_id == current_user.id,
        )
    ).scalar_one_or_none()
    if vote is None:
        db.add(ReviewVote(review_id=review_id, user_id=current_user.id, is_helpful=payload.is_helpful))
    else:
        vote.is_helpful = payload.is_helpful

    db.flush()
    sync_review_helpful_count(db, review_id)
    db.commit()
    return _to_review_response(_get_loaded_review(db, review_id))


@router.get("/reviews/moderation/queue", response_model=list[ReviewResponse])
def list_reviews_for_moderation(
    review_status: str | None = Query(default=None, alias="status"),
    db: Session = Depends(get_db),
    _mod: User = Depends(require_moderator_or_admin),
) -> list[ReviewResponse]:
    """Moderator / Admin xem danh sách bài đánh giá cần kiểm duyệt."""
    stmt = select(Review).options(joinedload(Review.movie), joinedload(Review.user))
    if review_status:
        stmt = stmt.where(Review.status == review_status)
    rows = db.execute(stmt.order_by(Review.created_at.desc())).scalars().all()
    return [_to_review_response(r) for r in rows]


@router.patch("/reviews/{review_id}/moderate", response_model=ReviewResponse)
def moderate_review(
    review_id: int,
    payload: ReviewModerationRequest,
    db: Session = Depends(get_db),
    mod_user: User = Depends(require_moderator_or_admin),
) -> ReviewResponse:
    """Moderator / Admin duyệt (approved) hoặc từ chối (rejected) bài đánh giá."""
    review = _get_loaded_review(db, review_id)
    review.status = payload.status
    review.moderated_by = mod_user.id
    review.moderation_note = payload.moderation_note

    db.flush()
    recalculate_movie_rating(db, review.movie_id)
    db.commit()
    return _to_review_response(_get_loaded_review(db, review_id))
