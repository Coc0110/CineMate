"""FastAPI application entrypoint cho CineMate."""

from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.router import api_router
from app.core.config import settings
from app.core.database import Base, SessionLocal, engine
from app.db_seed import seed_initial_data
import app.models  # noqa: F401 - Đăng ký đầy đủ ORM metadata trước create_all


@asynccontextmanager
async def lifespan(_app: FastAPI):
    """Khởi tạo schema và seed dữ liệu mẫu khi chạy local nếu được bật."""
    Base.metadata.create_all(bind=engine)
    if settings.SEED_ON_STARTUP:
        with SessionLocal() as db:
            seed_initial_data(db)
    yield


app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description=(
        "REST API cho ứng dụng cộng đồng đánh giá phim, tra cứu lịch chiếu "
        "và trợ lý Chatbot AI CineMate (5-Layer Guardrails + Tool Calling)."
    ),
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(api_router, prefix=settings.API_V1_PREFIX)
