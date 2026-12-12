"""Endpoints Tin tức, Đánh giá chuyên sâu và Khuyến mãi điện ảnh chuẩn Moveek."""

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.article import Article
from app.schemas.article import ArticleListOut, ArticleOut

router = APIRouter(prefix="/articles", tags=["Articles & News"])


@router.get("", response_model=ArticleListOut)
def list_articles(
    category: str | None = Query(default=None, description="news | review | promo | video"),
    q: str | None = Query(default=None, description="Từ khóa tìm kiếm tiêu đề/tóm tắt"),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
) -> ArticleListOut:
    """Lấy danh sách bài viết điện ảnh có lọc chuyên mục và phân trang."""
    stmt = select(Article)
    count_stmt = select(func.count(Article.id))

    if category and category.strip() and category.strip().lower() != "all":
        cat = category.strip().lower()
        stmt = stmt.where(Article.category == cat)
        count_stmt = count_stmt.where(Article.category == cat)

    if q and q.strip():
        kw = f"%{q.strip()}%"
        cond = or_(Article.title.ilike(kw), Article.summary.ilike(kw))
        stmt = stmt.where(cond)
        count_stmt = count_stmt.where(cond)

    total = int(db.execute(count_stmt).scalar_one() or 0)
    items = list(
        db.execute(
            stmt.order_by(Article.published_at.desc(), Article.id.desc())
            .offset(offset)
            .limit(limit)
        )
        .scalars()
        .all()
    )
    return ArticleListOut(total=total, items=items)


@router.get("/{article_id}", response_model=ArticleOut)
def get_article_detail(
    article_id: int,
    db: Session = Depends(get_db),
) -> Article:
    """Xem chi tiết bài viết và tăng lượt đọc."""
    article = db.get(Article, article_id)
    if article is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Không tìm thấy bài viết.",
        )
    article.view_count = int(article.view_count or 0) + 1
    db.commit()
    db.refresh(article)
    return article
