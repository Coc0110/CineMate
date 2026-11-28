"""Kiểm thử API Thống kê Dashboard Admin & báo cáo MAN104."""

from fastapi.testclient import TestClient

from tests.conftest import auth_headers


def test_admin_stats_endpoints(test_client: TestClient) -> None:
    user_hdr = auth_headers(test_client, "user1@cinemate.vn", "User@123")
    admin_hdr = auth_headers(test_client, "admin@cinemate.vn", "Admin@123")

    # User thường bị chặn truy cập stats
    assert test_client.get("/api/v1/stats/overview", headers=user_hdr).status_code == 403

    overview = test_client.get("/api/v1/stats/overview", headers=admin_hdr)
    assert overview.status_code == 200
    ov_data = overview.json()
    assert ov_data["total_movies"] >= 6
    assert ov_data["total_cinemas"] >= 4
    assert ov_data["total_users"] >= 4

    top_movies = test_client.get("/api/v1/stats/top-movies", headers=admin_hdr)
    assert top_movies.status_code == 200
    assert len(top_movies.json()) >= 6

    rating_dist = test_client.get("/api/v1/stats/rating-distribution", headers=admin_hdr)
    assert rating_dist.status_code == 200
    assert len(rating_dist.json()) >= 6

    chat_audit = test_client.get("/api/v1/stats/chatbot-audit", headers=admin_hdr)
    assert chat_audit.status_code == 200
    assert isinstance(chat_audit.json(), list)
