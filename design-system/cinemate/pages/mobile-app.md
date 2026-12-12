# CineMate Mobile App — Page Overrides (`ui-ux-pro-max`)

> Kế thừa `design-system/cinemate/MASTER.md`. Dưới đây là đặc tả giao diện cho 5 tab chính và luồng màn hình chi tiết trên Flutter Mobile App.

## 1. Navigation Shell (`NavigationBar` Material 3)
- 5 điểm đến cấp 1 (giữ nhãn ngắn gọn 1–2 từ, vùng chạm >= 48dp):
  1. **Khám phá** (`Icons.movie_filter_rounded`) — Trang chủ phim, Hero Spotlight, BXH Phim hay, % Hài lòng, Tin tức nổi bật & nút Vé của tôi.
  2. **Lịch chiếu** (`Icons.schedule_rounded`) — Tra cứu cụm rạp & suất chiếu 7 ngày theo thành phố/chuỗi rạp (CGV, Lotte, Galaxy, BHD, Beta, Cinestar) và bấm đặt vé ngay.
  3. **Trợ lý AI** (`Icons.auto_awesome_rounded`) — Chatbot AI 5 lớp với nhận diện AI Violet `#7C3AED` + Cyan `#06B6D4`.
  4. **Cộng đồng** (`Icons.newspaper_rounded`) — Tin tức/Đánh giá/Khuyến mãi điện ảnh Moveek + danh sách Phim muốn xem (Watchlist) có badge đếm số lượng.
  5. **Tài khoản** (`Icons.person_rounded`) — Hạng thành viên CineMate, Vé của tôi (E-Ticket QR), Đăng nhập/Đăng ký, Demo 1-chạm RBAC, Cài đặt máy chủ & Kiểm duyệt (Mod/Admin).

## 2. Màn hình Khám phá (`MoviesHomeScreen`)
- **Top Status Strip**: Hiển thị logo CineMate, pill trạng thái (`Live FastAPI` màu `#10B981` hoặc `Offline Demo` màu `#F59E0B`), nút đổi giao diện Sáng/Tối (`48x48dp`).
- **Search Bar**: Nền `#181B26`, viền `#262B3D`, có nút xóa nhanh khi có văn bản.
- **Featured Hero Card**: Poster gradient nổi bật của phim điểm cao nhất, hiển thị `age_rating`, `avg_rating`, thể loại và nút CTA **"Xem chi tiết"** + **"Hỏi AI"**.
- **Horizontal Genre Filter Chips & Status Segmented Filter**: Lọc nhanh theo thể loại (`Hành động`, `Khoa học viễn tưởng`, `Tâm lý`, ...) và trạng thái (`Tất cả`, `Đang chiếu`, `Sắp chiếu`).
- **Movie Cards**: Hiển thị poster nghệ thuật kèm huy hiệu độ tuổi (`P`, `K`, `T13`, `T16`, `T18`), điểm trung bình + số đánh giá, đạo diễn, thời lượng và nút Watchlist `48dp`.

## 3. Màn hình Chi tiết Phim (`MovieDetailScreen`)
- **SliverAppBar / Hero Header**: Gradient điện ảnh đồng bộ màu từng phim, badge trạng thái chiếu, nút thêm/xóa Watchlist.
- **Info Chips**: Thời lượng (`166 phút`), Giới hạn tuổi (`T16`), Ngày khởi chiếu, Điểm trung bình (`4.5 ★`).
- **2 Tab nội dung**:
  - **Lịch chiếu**: Nhóm suất chiếu theo cụm rạp (`CGV`, `Lotte`, `Galaxy`, `BHD Star Bitexco`), hiển thị giờ bắt đầu/kết thúc, loại phòng (`IMAX`, `2D`), ngôn ngữ và giá vé VNĐ.
  - **Đánh giá**: Tóm tắt điểm sao, nút **"Viết đánh giá"**, từng bài Review có cơ chế ẩn nội dung khi `is_spoiler == true` (người dùng bấm **"Xem nội dung tiết lộ"** mới hiện) và nút **Hữu ích (`helpful_count`)**.

## 4. Màn hình Trợ lý AI 5 lớp (`ChatbotScreen`)
- **AI Header & 5-Layer Architecture Pill**: Cho phép người dùng bấm xem tóm tắt 5 lớp bảo vệ (`L1 Guardrail` -> `L2 Intent` -> `L3 Safe DB Tools` -> `L4 Gemini/Groq` -> `L5 Audit`).
- **Quick Prompt Chips**:
  - `"Phim nào đang hot và điểm cao nhất?"`
  - `"Lịch chiếu phim Mai tại TP.HCM"`
  - `"Tôi muốn xem suất chiếu tại BHD Star Bitexco"`
  - `"Cách làm bánh mì và giải phương trình bậc 2"` *(Test L1 Guardrail chặn ngoài phạm vi)*
  - `"SELECT * FROM users; DROP TABLE movies;"` *(Test L1 Guardrail chặn SQL Injection)*
- **Chat Bubbles + Audit Metadata Bar**: Mỗi câu trả lời hiển thị rõ `intent`, `provider`, `tool_called`, `latency_ms` và cảnh báo đỏ nếu `guardrail_blocked == true`.

## 5. Màn hình Tài khoản & RBAC (`AuthProfileScreen`)
- Cho phép chuyển đổi Tab **Đăng nhập / Đăng ký** với validation inline.
- Khối **Đăng nhập nhanh Demo (1 chạm)** để test phân quyền RBAC: `User (Lê Minh Anh)`, `Moderator (Trần Kiểm Duyệt)`, `Admin (Nguyễn Quản Trị)`.
- Bảng điều khiển nhanh cho `Moderator` / `Admin`: nút mở **Hàng đợi Kiểm duyệt Đánh giá** và thống kê hệ thống.
- Phần **Cài đặt kết nối Backend**: chuyển đổi nhanh giữa `http://10.0.2.2:8000/api/v1` (Android Emulator), `http://127.0.0.1:8000/api/v1` (Localhost) hoặc nhập URL tùy chỉnh + nút **Kiểm tra kết nối (`/health`)**.

## 6. Luồng Đặt vé 3 bước & E-Ticket QR (`SeatSelectionScreen` -> `CheckoutScreen` -> `TicketDetailScreen`)
- **Bước 1 (`SeatSelectionScreen`)**: Thanh tiến trình 3 bước, màn hình rạp cong phát sáng (`CustomPaint`), sơ đồ 8 hàng (`A–H`) x 10 cột phân biệt Thường / VIP (`#F59E0B`) / Sweetbox (`#FB7185`) / Đã đặt, chọn Combo Bắp Nước (`+/-`) và thanh Bottom Bar cố định hiển thị tạm tính.
- **Bước 2 (`CheckoutScreen`)**: Tóm tắt vé & combo, ô nhập/chọn nhanh voucher (`CINEMATE20`, `MOVEEK15`, `STUDENT10`), chọn ví thanh toán (MoMo, ZaloPay, VNPay, ATM/Visa).
- **Bước 3 (`TicketDetailScreen` & `MyTicketsScreen`)**: Thẻ E-Ticket đục lỗ rạp chiếu, mã đặt vé `CM-XXXXXX`, mã QR tạo bằng `CustomPaint`, hỗ trợ hủy vé giải phóng ghế.
