"""Kiểm thử API Phim, Thể loại, Watchlist, Cụm rạp và Lịch chiếu."""

from datetime import datetime, timedelta, timezone

from fastapi.testclient import TestClient

from tests.conftest import auth_headers


def test_movies_search_filter_and_admin_crud(test_client: TestClient) -> None:
    # Danh sách thể loại & tìm kiếm phim
    genres_resp = test_client.get("/api/v1/genres")
    assert genres_resp.status_code == 200
    genres = genres_resp.json()
    assert len(genres) >= 6

    search_resp = test_client.get("/api/v1/movies", params={"search": "Dune"})
    assert search_resp.status_code == 200
    assert search_resp.json()["total"] >= 1
    assert "Dune" in search_resp.json()["items"][0]["title"]

    # User thường không được tạo phim
    user_hdr = auth_headers(test_client, "user1@cinemate.vn", "User@123")
    forbidden = test_client.post(
        "/api/v1/movies",
        headers=user_hdr,
        json={
            "title": "Phim Test User",
            "slug": "phim-test-user",
            "duration_minutes": 110,
        },
    )
    assert forbidden.status_code == 403

    # Admin tạo, sửa và xóa phim
    admin_hdr = auth_headers(test_client, "admin@cinemate.vn", "Admin@123")
    created = test_client.post(
        "/api/v1/movies",
        headers=admin_hdr,
        json={
            "title": "Oppenheimer",
            "original_title": "Oppenheimer",
            "slug": "oppenheimer-test",
            "synopsis": "Phim tiểu sử về nhà vật lý J. Robert Oppenheimer.",
            "director": "Christopher Nolan",
            "duration_minutes": 180,
            "age_rating": "T18",
            "status": "now_showing",
            "genre_ids": [genres[0]["id"]],
        },
    )
    assert created.status_code == 201, created.text
    movie_id = created.json()["id"]

    updated = test_client.patch(
        f"/api/v1/movies/{movie_id}",
        headers=admin_hdr,
        json={"age_rating": "T16"},
    )
    assert updated.status_code == 200
    assert updated.json()["age_rating"] == "T16"

    # Watchlist của User
    add_wl = test_client.post(f"/api/v1/watchlist/{movie_id}", headers=user_hdr)
    assert add_wl.status_code == 201
    wl = test_client.get("/api/v1/watchlist", headers=user_hdr)
    assert any(m["id"] == movie_id for m in wl.json())
    assert test_client.delete(f"/api/v1/watchlist/{movie_id}", headers=user_hdr).status_code == 200

    assert test_client.delete(f"/api/v1/movies/{movie_id}", headers=admin_hdr).status_code == 204


def test_cinemas_and_showtimes_flow(test_client: TestClient) -> None:
    cinemas = test_client.get("/api/v1/cinemas").json()
    assert len(cinemas) >= 4

    showtimes = test_client.get("/api/v1/showtimes").json()
    assert len(showtimes) >= 4

    admin_hdr = auth_headers(test_client, "admin@cinemate.vn", "Admin@123")
    movie_id = test_client.get("/api/v1/movies").json()["items"][0]["id"]
    theater_id = cinemas[0]["theaters"][0]["id"]

    start = datetime.now(timezone.utc) + timedelta(days=2)
    end = start + timedelta(hours=2)
    created_st = test_client.post(
        "/api/v1/showtimes",
        headers=admin_hdr,
        json={
            "movie_id": movie_id,
            "theater_id": theater_id,
            "start_time": start.isoformat(),
            "end_time": end.isoformat(),
            "price": 110000,
            "language_format": "2D Phụ đề Việt",
        },
    )
    assert created_st.status_code == 201, created_st.text
    st_id = created_st.json()["id"]
    assert test_client.delete(f"/api/v1/showtimes/{st_id}", headers=admin_hdr).status_code == 204
