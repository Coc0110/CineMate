"""Endpoints xác thực (Auth) và quản lý người dùng (RBAC)."""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.api.deps import get_current_user, require_admin
from app.core.database import get_db
from app.core.security import UserRole, create_access_token, hash_password, verify_password
from app.models.user import Role, User
from app.schemas.auth import (
    TokenResponse,
    UserLoginRequest,
    UserRegisterRequest,
    UserResponse,
    UserRoleUpdateRequest,
)

router = APIRouter(prefix="/auth", tags=["Authentication & Users"])


def _to_user_response(user: User) -> UserResponse:
    """Chuyển ORM User thành UserResponse."""
    return UserResponse(
        id=user.id,
        email=user.email,
        full_name=user.full_name,
        avatar_url=user.avatar_url,
        role=user.role.name if user.role else UserRole.USER.value,
        is_active=user.is_active,
        created_at=user.created_at,
    )


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register(payload: UserRegisterRequest, db: Session = Depends(get_db)) -> TokenResponse:
    """Đăng ký tài khoản thành viên mới (mặc định vai trò user)."""
    existing = db.execute(select(User).where(User.email == payload.email)).scalar_one_or_none()
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email này đã được đăng ký.",
        )

    user_role = db.execute(select(Role).where(Role.name == UserRole.USER.value)).scalar_one_or_none()
    if user_role is None:
        user_role = Role(name=UserRole.USER.value, description="Người dùng thường")
        db.add(user_role)
        db.flush()

    user = User(
        email=payload.email,
        password_hash=hash_password(payload.password),
        full_name=payload.full_name.strip(),
        role_id=user_role.id,
        is_active=True,
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    user.role = user_role

    token = create_access_token(subject=user.id, role=user_role.name)
    return TokenResponse(access_token=token, user=_to_user_response(user))


@router.post("/login", response_model=TokenResponse)
def login(payload: UserLoginRequest, db: Session = Depends(get_db)) -> TokenResponse:
    """Đăng nhập bằng email và mật khẩu để nhận JWT Bearer Token."""
    user = (
        db.execute(
            select(User)
            .options(joinedload(User.role))
            .where(User.email == payload.email)
        )
        .scalar_one_or_none()
    )
    if user is None or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Email hoặc mật khẩu không chính xác.",
        )
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Tài khoản hiện đang bị khóa.",
        )

    role_name = user.role.name if user.role else UserRole.USER.value
    token = create_access_token(subject=user.id, role=role_name)
    return TokenResponse(access_token=token, user=_to_user_response(user))


@router.get("/me", response_model=UserResponse)
def get_me(current_user: User = Depends(get_current_user)) -> UserResponse:
    """Lấy thông tin tài khoản hiện đang đăng nhập."""
    return _to_user_response(current_user)


@router.get("/users", response_model=list[UserResponse])
def list_users(
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> list[UserResponse]:
    """Admin xem danh sách toàn bộ người dùng."""
    users = (
        db.execute(select(User).options(joinedload(User.role)).order_by(User.id.asc()))
        .scalars()
        .all()
    )
    return [_to_user_response(u) for u in users]


@router.patch("/users/{user_id}", response_model=UserResponse)
def update_user_role_or_status(
    user_id: int,
    payload: UserRoleUpdateRequest,
    db: Session = Depends(get_db),
    _admin: User = Depends(require_admin),
) -> UserResponse:
    """Admin thay đổi vai trò (user/moderator/admin) hoặc khóa/mở khóa tài khoản."""
    user = (
        db.execute(select(User).options(joinedload(User.role)).where(User.id == user_id))
        .scalar_one_or_none()
    )
    if user is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Không tìm thấy người dùng.")

    if payload.role is not None:
        target_role = db.execute(select(Role).where(Role.name == payload.role.value)).scalar_one_or_none()
        if target_role is None:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Vai trò không tồn tại.")
        user.role_id = target_role.id
        user.role = target_role

    if payload.is_active is not None:
        user.is_active = payload.is_active

    db.commit()
    db.refresh(user)
    return _to_user_response(user)
