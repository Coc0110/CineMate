"""Thiết lập kết nối cơ sở dữ liệu (PostgreSQL / SQLite fallback) qua SQLAlchemy."""

from collections.abc import Generator
from typing import Any

from sqlalchemy import create_engine, event
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

from app.core.config import settings


def create_db_engine(database_url: str):
    """Khởi tạo SQLAlchemy engine phù hợp với PostgreSQL hoặc SQLite."""
    normalized_url = database_url
    if normalized_url.startswith("postgresql://"):
        # SQLAlchemy 2.1+ mặc định tìm psycopg3 nếu không chỉ rõ +psycopg2
        normalized_url = normalized_url.replace("postgresql://", "postgresql+psycopg2://", 1)

    connect_args: dict[str, Any] = {}
    if normalized_url.startswith("sqlite"):
        connect_args["check_same_thread"] = False

    db_engine = create_engine(normalized_url, pool_pre_ping=True, connect_args=connect_args)

    if normalized_url.startswith("sqlite"):
        @event.listens_for(db_engine, "connect")
        def _set_sqlite_pragma(dbapi_connection, _connection_record):
            cursor = dbapi_connection.cursor()
            cursor.execute("PRAGMA foreign_keys=ON")
            cursor.close()

    return db_engine


engine = create_db_engine(settings.DATABASE_URL)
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
