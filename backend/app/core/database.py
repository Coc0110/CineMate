"""Thiết lập kết nối PostgreSQL qua SQLAlchemy."""

from collections.abc import Generator

from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

from app.core.config import settings

engine = create_engine(settings.DATABASE_URL, pool_pre_ping=True)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


class Base(DeclarativeBase):
    """Base class cho tất cả SQLAlchemy ORM models."""


def get_db() -> Generator[Session, None, None]:
    """Dependency cung cấp DB session cho mỗi request và tự động đóng sau khi xong."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
