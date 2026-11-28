# CineMate Mobile App (Flutter / Android APK)

Ứng dụng di động dành cho Người xem phim và Reviewer, thiết kế theo **Design System `ui-ux-pro-max`** (`design-system/cinemate/MASTER.md` + `pages/mobile-app.md`) và kết nối trực tiếp với FastAPI Backend (`/api/v1`).

## 1. Tính năng đã hoàn thiện

1. **Khám phá Phim (`features/movies/movies_home_screen.dart`)**:
   - Giao diện **OLED Dark Cinema** (`#0A0B0E`) kết hợp hỗ trợ chuyển đổi **Light Mode** động.
   - Banner Hero Spotlight cho phim nổi bật nhất, thanh tìm kiếm Full-Text, lọc theo Thể loại (`Genres`), Trạng thái (`Đang chiếu` / `Sắp chiếu`) và Sắp xếp (`Điểm cao`, `Mới nhất`, `Tên A-Z`).
   - Tự động đồng bộ dữ liệu thật từ FastAPI PostgreSQL 16 và hỗ trợ **Offline Demo Mode** mượt mà khi chưa bật Backend.
2. **Chi tiết Phim & Đánh giá (`movie_detail_screen.dart`, `features/reviews/`)**:
   - Xem metadata đầy đủ (độ tuổi `P/K/T13/T16/T18`, đạo diễn, diễn viên, thời lượng, điểm trung bình).
   - Xem suất chiếu theo cụm rạp, đọc đánh giá cộng đồng (có ẩn/hiện nội dung **Spoiler**), bấm **Hữu ích (`vote`)**, và viết bài đánh giá mới 1–5 sao.
   - **Kiểm duyệt Review (Moderator / Admin RBAC)**: mở Hàng đợi Kiểm duyệt để Duyệt / Từ chối bài viết.
3. **Tra cứu Lịch chiếu & Cụm rạp (`features/showtimes/showtimes_screen.dart`)**:
   - Lọc theo thành phố (`TP.HCM`, `Hà Nội`) và từng cụm rạp (`CGV`, `Lotte`, `Galaxy`, `BHD Star Bitexco`).
4. **Trợ lý Điện ảnh AI 5 Lớp (`features/chatbot/chatbot_screen.dart`)**:
   - Phong cách **AI-Native UI** (`#7C3AED` + `#06B6D4`), nút hỏi nhanh 1 chạm (bao gồm kịch bản kiểm thử Guardrail chặn ngoài phạm vi & SQL Injection), hiển thị thanh Audit Metadata 5 lớp (`Intent`, `Tool`, `Provider`, `Latency ms`).
5. **Watchlist & Tài khoản (`watchlist_screen.dart`, `features/auth/auth_profile_screen.dart`)**:
   - Lưu phim muốn xem, Đăng nhập / Đăng ký JWT, **Đăng nhập nhanh Demo 1-chạm (User / Moderator / Admin)**, cấu hình địa chỉ FastAPI (`10.0.2.2:8000` cho Emulator hoặc `127.0.0.1:8000` cho máy local).

## 2. Chạy ứng dụng & Build `.apk`

Từ thư mục `mobile/` (trên máy đã cài Flutter SDK):

```bash
flutter create . --project-name cinemate_mobile --platforms=android
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

*(Lưu ý: Không ghi đè thư mục `lib/` và `test/` khi chạy `flutter create .`)*

## 3. Xem trước UI trên trình duyệt (Không cần Flutter SDK)

Mở trực tiếp file `docs/03-design-architecture/CineMate_Mobile_UI_Preview.html` bằng Chrome/Edge để tương tác với toàn bộ 5 màn hình theo chuẩn `ui-ux-pro-max`.
