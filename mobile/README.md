# CineMate Mobile App (Flutter / Android APK)

Ứng dụng di động dành cho Người xem phim và Reviewer, giao tiếp với Backend qua REST API (`/api/v1`).

## Cấu trúc thư mục `lib/`

- `lib/main.dart` — Điểm khởi chạy ứng dụng.
- `lib/core/` — Cấu hình dùng chung (`constants/`, `network/`, `theme/`).
- `lib/features/` — Tách code độc lập theo từng tính năng (`auth/`, `movies/`, `showtimes/`, `reviews/`, `chatbot/`).
- `lib/shared/widgets/` — Các widget dùng chung giữa các màn hình.

## Khởi tạo Flutter project (chạy 1 lần ở Sprint 1)

```bash
flutter create . --project-name cinemate_mobile
```
*(Chú ý: Không ghi đè file trong `lib/` khi chạy `flutter create` hoặc giữ nguyên cấu trúc thư mục `lib/` hiện có).*
