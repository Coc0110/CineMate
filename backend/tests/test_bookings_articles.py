"""Kiểm thử API Sơ đồ ghế, Đặt vé E-Ticket, Hủy vé và Tin tức điện ảnh Moveek."""

from fastapi.testclient import TestClient

from tests.conftest import auth_headers


def test_seat_map_booking_and_cancel_flow(test_client: TestClient) -> None:
    showtimes = test_client.get("/api/v1/showtimes").json()
    assert len(showtimes) >= 5
    showtime = showtimes[0]
    showtime_id = showtime["id"]
    base_price = float(showtime["price"])

    # 1. Lấy sơ đồ ghế + combos + vouchers
    seat_resp = test_client.get(f"/api/v1/showtimes/{showtime_id}/seats")
    assert seat_resp.status_code == 200, seat_resp.text
    seat_data = seat_resp.json()
    assert seat_data["showtime_id"] == showtime_id
    assert len(seat_data["rows"]) == 8
    assert seat_data["cols"] == 10
    assert len(seat_data["combos"]) >= 3
    assert any(v["code"] == "CINEMATE20" for v in seat_data["vouchers"])

    # Chọn 2 ghế VIP chưa bị đặt (hàng F luôn trống ban đầu nếu chưa ai đặt)
    booked_set = set(seat_data["booked_seats"])
    pick_seats = [s for s in ("F1", "F2", "F3", "F4") if s not in booked_set][:2]
    assert len(pick_seats) == 2

    # 2. Chưa đăng nhập không được đặt vé
    unauth = test_client.post(
        "/api/v1/bookings",
        json={"showtime_id": showtime_id, "seats": pick_seats, "combos": []},
    )
    assert unauth.status_code == 401

    # 3. Đặt vé kèm Combo Solo + Voucher CINEMATE20
    user_hdr = auth_headers(test_client, "user1@cinemate.vn", "User@123")
    create_resp = test_client.post(
        "/api/v1/bookings",
        headers=user_hdr,
        json={
            "showtime_id": showtime_id,
            "seats": pick_seats,
            "combos": [{"id": "combo_solo", "qty": 1}],
            "voucher_code": "CINEMATE20",
            "payment_method": "momo",
        },
    )
    assert create_resp.status_code == 201, create_resp.text
    booking = create_resp.json()
    assert booking["booking_code"].startswith("CM-")
    assert booking["seats"] == pick_seats
    assert booking["status"] == "confirmed"

    expected_subtotal = 2 * (base_price + 15000.0) + 79000.0
    expected_discount = float(round(expected_subtotal * 0.2))
    assert booking["discount_amount"] == expected_discount
    assert booking["total_amount"] == expected_subtotal - expected_discount

    # 4. Đặt trùng ghế đang confirmed -> 409 Conflict
    dup_resp = test_client.post(
        "/api/v1/bookings",
        headers=user_hdr,
        json={"showtime_id": showtime_id, "seats": [pick_seats[0]], "combos": []},
    )
    assert dup_resp.status_code == 409

    # 5. Lấy danh sách vé của tôi
    my_resp = test_client.get("/api/v1/bookings/my", headers=user_hdr)
    assert my_resp.status_code == 200
    assert any(b["booking_code"] == booking["booking_code"] for b in my_resp.json())

    # 6. Hủy vé và kiểm tra ghế đã được giải phóng khỏi sơ đồ
    cancel_resp = test_client.post(
        f"/api/v1/bookings/{booking['id']}/cancel",
        headers=user_hdr,
    )
    assert cancel_resp.status_code == 200
    assert cancel_resp.json()["status"] == "cancelled"

    seat_after = test_client.get(f"/api/v1/showtimes/{showtime_id}/seats").json()
    for seat in pick_seats:
        assert seat not in seat_after["booked_seats"]


def test_articles_list_filter_and_detail_view_count(test_client: TestClient) -> None:
    list_resp = test_client.get("/api/v1/articles")
    assert list_resp.status_code == 200, list_resp.text
    data = list_resp.json()
    assert data["total"] >= 6

    promo_resp = test_client.get("/api/v1/articles", params={"category": "promo"})
    assert promo_resp.status_code == 200
    promo_items = promo_resp.json()["items"]
    assert len(promo_items) >= 1
    assert all(item["category"] == "promo" for item in promo_items)

    article_id = promo_items[0]["id"]
    prev_views = promo_items[0]["view_count"]

    detail_resp = test_client.get(f"/api/v1/articles/{article_id}")
    assert detail_resp.status_code == 200
    assert detail_resp.json()["view_count"] == prev_views + 1
