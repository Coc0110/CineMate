"""Kiểm tra endpoint health check và tài liệu Swagger/OpenAPI."""

from fastapi.testclient import TestClient


def test_health_check(test_client: TestClient) -> None:
    response = test_client.get("/api/v1/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "cinemate-backend"}


def test_openapi_schema_available(test_client: TestClient) -> None:
    response = test_client.get("/openapi.json")
    assert response.status_code == 200
    data = response.json()
    assert data["info"]["title"] == "CineMate API"
    assert "/api/v1/movies" in data["paths"]
    assert "/api/v1/chatbot/ask" in data["paths"]
