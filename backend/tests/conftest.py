"""Cấu hình Pytest dùng database SQLite cô lập cho từng lần chạy test."""

from collections.abc import Generator
from pathlib import Path

from fastapi.testclient import TestClient
import pytest
from sqlalchemy.orm import Session, sessionmaker

import app.models  # noqa: F401
from app.core.config import settings
from app.core.database import Base, create_db_engine, get_db
from app.db_seed import seed_initial_data
import app.main as main_module
from app.main import app
from app.services.chatbot.llm_provider import clear_chat_cache


@pytest.fixture(scope="session")
def test_client(tmp_path_factory: pytest.TempPathFactory) -> Generator[TestClient, None, None]:
    """Khởi tạo DB test sạch, nạp seed mẫu và override get_db dependency."""
    db_file: Path = tmp_path_factory.mktemp("db") / "test_cinemate.db"
    test_engine = create_db_engine(f"sqlite:///{db_file}")
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=test_engine)

    Base.metadata.create_all(bind=test_engine)
    with TestingSessionLocal() as db:
        seed_initial_data(db)

    def _override_get_db() -> Generator[Session, None, None]:
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    prev_seed_flag = settings.SEED_ON_STARTUP
    prev_main_engine = main_module.engine
    settings.SEED_ON_STARTUP = False
    main_module.engine = test_engine
    app.dependency_overrides[get_db] = _override_get_db
    clear_chat_cache()
    with TestClient(app) as client:
        yield client
    app.dependency_overrides.clear()
    main_module.engine = prev_main_engine
    settings.SEED_ON_STARTUP = prev_seed_flag
    test_engine.dispose()


def auth_headers(client: TestClient, email: str, password: str) -> dict[str, str]:
    """Đăng nhập tài khoản mẫu và trả về Authorization header."""
    resp = client.post("/api/v1/auth/login", json={"email": email, "password": password})
    assert resp.status_code == 200, resp.text
    token = resp.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}
