"""Kiểm thử đăng ký, đăng nhập JWT và phân quyền RBAC 3 vai trò (user, moderator, admin)."""

from fastapi.testclient import TestClient

from tests.conftest import auth_headers


def test_register_login_and_me(test_client: TestClient) -> None:
    reg = test_client.post(
        "/api/v1/auth/register",
        json={
            "email": "newmember@cinemate.vn",
            "password": "Password@123",
            "full_name": "Thành Viên Mới",
        },
    )
    assert reg.status_code == 201, reg.text
    reg_data = reg.json()
    assert reg_data["user"]["role"] == "user"
    token = reg_data["access_token"]

    me = test_client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert me.status_code == 200
    assert me.json()["email"] == "newmember@cinemate.vn"

    # Đăng ký trùng email phải trả về 409
    dup = test_client.post(
        "/api/v1/auth/register",
        json={
            "email": "newmember@cinemate.vn",
            "password": "Password@123",
            "full_name": "Trùng Email",
        },
    )
    assert dup.status_code == 409


def test_rbac_permissions_three_roles(test_client: TestClient) -> None:
    user_hdr = auth_headers(test_client, "user1@cinemate.vn", "User@123")
    mod_hdr = auth_headers(test_client, "mod@cinemate.vn", "Mod@123")
    admin_hdr = auth_headers(test_client, "admin@cinemate.vn", "Admin@123")

    # Chưa đăng nhập truy cập /auth/users -> 401
    assert test_client.get("/api/v1/auth/users").status_code == 401

    # User thường và Moderator không được xem danh sách user toàn hệ thống -> 403
    assert test_client.get("/api/v1/auth/users", headers=user_hdr).status_code == 403
    assert test_client.get("/api/v1/auth/users", headers=mod_hdr).status_code == 403

    # Admin được phép xem và cập nhật vai trò/trạng thái
    users_resp = test_client.get("/api/v1/auth/users", headers=admin_hdr)
    assert users_resp.status_code == 200
    assert len(users_resp.json()) >= 4

    # User không được phép xem moderation queue, Moderator được phép
    assert test_client.get("/api/v1/reviews/moderation/queue", headers=user_hdr).status_code == 403
    assert test_client.get("/api/v1/reviews/moderation/queue", headers=mod_hdr).status_code == 200
