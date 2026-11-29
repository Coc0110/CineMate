"""Cấu hình ứng dụng đọc từ biến môi trường / file .env."""

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Cấu hình trung tâm cho CineMate Backend."""

    PROJECT_NAME: str = "CineMate API"
    VERSION: str = "1.0.0"
    API_V1_PREFIX: str = "/api/v1"

    # Mặc định kết nối SQLite cục bộ nếu chưa cấu hình PostgreSQL trong .env,
    # giúp chạy nhanh ngay khi dev/test; Docker & Production dùng postgresql://...
    DATABASE_URL: str = "sqlite:///./cinemate_local.db"
    SEED_ON_STARTUP: bool = True

    JWT_SECRET_KEY: str = "dev-secret-change-in-production"
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 120

    GEMINI_API_KEY: str = ""
    GEMINI_MODEL: str = "gemini-2.0-flash"
    GROQ_API_KEY: str = ""
    GROQ_MODEL: str = "llama-3.3-70b-versatile"
    AI_CACHE_ENABLED: bool = True
    AI_MAX_INPUT_LENGTH: int = 500

    TMDB_API_KEY: str = ""
    TMDB_READ_ACCESS_TOKEN: str = ""

    ALLOWED_ORIGINS: str = "http://localhost:5173,http://localhost:3000"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def cors_origins(self) -> list[str]:
        """Chuyển chuỗi ALLOWED_ORIGINS thành danh sách URL hợp lệ."""
        return [origin.strip() for origin in self.ALLOWED_ORIGINS.split(",") if origin.strip()]


settings = Settings()
