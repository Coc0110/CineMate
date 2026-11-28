"""Pydantic v2 Schemas cho xác thực (Auth) và quản lý người dùng (Users)."""

from datetime import datetime

from pydantic import BaseModel, ConfigDict, EmailStr, Field

from app.core.security import UserRole


class UserRegisterRequest(BaseModel):
    """Dữ liệu đăng ký tài khoản mới."""

    email: EmailStr
    password: str = Field(min_length=6, max_length=128)
    full_name: str = Field(min_length=2, max_length=120)


class UserLoginRequest(BaseModel):
    """Dữ liệu đăng nhập."""

    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class UserResponse(BaseModel):
    """Thông tin người dùng trả về qua API."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    email: EmailStr
    full_name: str
    avatar_url: str | None = None
    role: str
    is_active: bool
    created_at: datetime


class TokenResponse(BaseModel):
    """Token JWT kèm thông tin tài khoản."""

    access_token: str
    token_type: str = "bearer"
    user: UserResponse


class UserRoleUpdateRequest(BaseModel):
    """Admin cập nhật vai trò hoặc trạng thái hoạt động của người dùng."""

    role: UserRole | None = None
    is_active: bool | None = None
