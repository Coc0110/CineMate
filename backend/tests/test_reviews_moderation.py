"""Kiểm thử API Review, đồng bộ avg_rating, vote hữu ích và kiểm duyệt Moderator."""

from fastapi.testclient import TestClient

from tests.conftest import auth_headers


def test_review_lifecycle_rating_recalc_and_moderation(test_client: TestClient) -> None:
    user1_hdr = auth_headers(test_client, "user1@cinemate.vn", "User@123")
    user2_hdr = auth_headers(test_client, "user2@cinemate.vn", "User@123")
    mod_hdr = auth_headers(test_client, "mod@cinemate.vn", "Mod@123")

    # Lấy phim Kung Fu Panda 4 (chưa có review nào trong seed)
    movies = test_client.get("/api/v1/movies", params={"search": "Kung Fu Panda"}).json()["items"]
    assert len(movies) == 1
    movie_id = movies[0]["id"]
    assert movies[0]["review_count"] == 0

    # User1 đăng review 5 sao
    r1 = test_client.post(
        f"/api/v1/movies/{movie_id}/reviews",
        headers=user1_hdr,
        json={
            "title": "Hoạt hình rất vui nhộn",
            "content": "Phim giải trí nhẹ nhàng, cả gia đình xem đều cười rất thoải mái.",
            "rating": 5,
            "is_spoiler": False,
        },
    )
    assert r1.status_code == 201, r1.text
    rev1_id = r1.json()["id"]

    # Đăng trùng review lần 2 bị chặn 409
    dup = test_client.post(
        f"/api/v1/movies/{movie_id}/reviews",
        headers=user1_hdr,
        json={
            "title": "Spam review",
            "content": "Nội dung lặp lại để thử nghiệm chặn trùng.",
            "rating": 1,
        },
    )
    assert dup.status_code == 409

    # User2 đăng review 3 sao và vote hữu ích cho User1
    r2 = test_client.post(
        f"/api/v1/movies/{movie_id}/reviews",
        headers=user2_hdr,
        json={
            "title": "Ổn nhưng chưa bằng phần 1",
            "content": "Hình ảnh đẹp nhưng tuyến phản diện hơi vội ở đoạn cuối.",
            "rating": 3,
            "is_spoiler": False,
        },
    )
    assert r2.status_code == 201, r2.text
    rev2_id = r2.json()["id"]

    voted = test_client.post(
        f"/api/v1/reviews/{rev1_id}/vote",
        headers=user2_hdr,
        json={"is_helpful": True},
    )
    assert voted.status_code == 200
    assert voted.json()["helpful_count"] == 1

    # Kiểm tra avg_rating = (5 + 3) / 2 = 4.0
    movie_detail = test_client.get(f"/api/v1/movies/{movie_id}").json()
    assert movie_detail["review_count"] == 2
    assert movie_detail["avg_rating"] == 4.0

    # Moderator từ chối (reject) review 2 -> avg_rating phải tự động cập nhật về 5.0
    moderated = test_client.patch(
        f"/api/v1/reviews/{rev2_id}/moderate",
        headers=mod_hdr,
        json={"status": "rejected", "moderation_note": "Kiểm tra luồng ẩn review"},
    )
    assert moderated.status_code == 200
    assert moderated.json()["status"] == "rejected"

    movie_after = test_client.get(f"/api/v1/movies/{movie_id}").json()
    assert movie_after["review_count"] == 1
    assert movie_after["avg_rating"] == 5.0

    # Dọn dữ liệu review test
    assert test_client.delete(f"/api/v1/reviews/{rev1_id}", headers=mod_hdr).status_code == 204
    assert test_client.delete(f"/api/v1/reviews/{rev2_id}", headers=mod_hdr).status_code == 204

    # Không cho phép đánh giá phim sắp chiếu (coming_soon)
    coming_soon = test_client.get("/api/v1/movies", params={"status": "coming_soon"}).json()["items"]
    assert len(coming_soon) >= 1
    cs_resp = test_client.post(
        f"/api/v1/movies/{coming_soon[0]['id']}/reviews",
        headers=user1_hdr,
        json={
            "title": "Chưa xem nhưng chấm thử",
            "content": "Phim chưa chiếu không được phép gửi đánh giá.",
            "rating": 5,
        },
    )
    assert cs_resp.status_code == 400
