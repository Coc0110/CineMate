"""Khung xác thực JWT và phân quyền RBAC (user, moderator, admin)."""

from datetime import datetime, timedelta, timezone
from enum import StrEnum
from typing import Any

import bcrypt
from jose import JWTError, jwt

from app.core.config import settings


class UserRole(StrEnum):
    """3 vai trò bắt buộc trong hệ thống CineMate."""

    USER = "user"
    MODERATOR = "moderator"
    ADMIN = "admin"


def hash_password(password: str) -> str:
    """Băm mật khẩu bằng bcrypt tương thích Python 3.13."""
    password_bytes = password.encode("utf-8")
    salt = bcrypt.gensalt(rounds=12)
    return bcrypt.hashpw(password_bytes, salt).decode("utf-8")


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Kiểm tra mật khẩu thuần với mật khẩu đã băm."""
    try:
        return bcrypt.checkpw(plain_password.encode("utf-8"), hashed_password.encode("utf-8"))
    except ValueError:
        return False


def create_access_token(
    subject: str | int,
    role: UserRole | str,
    expires_delta: timedelta | None = None,
) -> str:
    """Tạo JWT access token gắn user_id (sub) và role."""
    role_value = role.value if isinstance(role, UserRole) else str(role)
    expire = datetime.now(timezone.utc) + (
        expires_delta or timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    )
    payload: dict[str, Any] = {"sub": str(subject), "role": role_value, "exp": expire}
    return jwt.encode(payload, settings.JWT_SECRET_KEY, algorithm=settings.JWT_ALGORITHM)


def decode_access_token(token: str) -> dict[str, Any] | None:
    """Giải mã JWT token; trả None nếu không hợp lệ hoặc hết hạn."""
    try:
        return jwt.decode(token, settings.JWT_SECRET_KEY, algorithms=[settings.JWT_ALGORITHM])
    except JWTError:
        return None
