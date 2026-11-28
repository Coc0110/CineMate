"""Dependencies xác thực JWT và kiểm tra phân quyền RBAC 3 vai trò."""

from collections.abc import Callable

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.core.database import get_db
from app.core.security import UserRole, decode_access_token
from app.models.user import User

bearer_scheme = HTTPBearer(auto_error=False)


def _resolve_user_from_token(db: Session, token: str) -> User | None:
    """Giải mã JWT và tải User kèm Role từ DB."""
    payload = decode_access_token(token)
    if not payload or "sub" not in payload:
        return None
    try:
        user_id = int(payload["sub"])
    except (TypeError, ValueError):
        return None

    return (
        db.execute(
            select(User)
            .options(joinedload(User.role))
            .where(User.id == user_id)
        )
        .scalar_one_or_none()
    )


def get_optional_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User | None:
    """Trả về User hiện tại nếu có Bearer token hợp lệ, ngược lại trả None."""
    if credentials is None or not credentials.credentials:
        return None
    user = _resolve_user_from_token(db, credentials.credentials)
    if user is None or not user.is_active:
        return None
    return user


def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User:
    """Bắt buộc đăng nhập với JWT hợp lệ và tài khoản đang hoạt động."""
    if credentials is None or not credentials.credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Vui lòng đăng nhập để thực hiện thao tác này.",
        )

    user = _resolve_user_from_token(db, credentials.credentials)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token xác thực không hợp lệ hoặc đã hết hạn.",
        )
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Tài khoản của bạn đã bị khóa.",
        )
    return user


def require_roles(*allowed_roles: UserRole) -> Callable[[User], User]:
    """Tạo dependency kiểm tra người dùng thuộc nhóm vai trò được phép."""
    allowed_names = {role.value for role in allowed_roles}

    def _checker(current_user: User = Depends(get_current_user)) -> User:
        role_name = current_user.role.name if current_user.role else ""
        if role_name not in allowed_names:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Bạn không có quyền truy cập chức năng này.",
            )
        return current_user

    return _checker


require_moderator_or_admin = require_roles(UserRole.MODERATOR, UserRole.ADMIN)
require_admin = require_roles(UserRole.ADMIN)
