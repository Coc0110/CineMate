# CineMate Admin Web (React + Vite + TailwindCSS / Ant Design)

Trang web quản trị dành cho **Admin** và **Moderator** (quản lý phim, lịch chiếu, duyệt review, xem Dashboard & Log Chatbot).

## Cấu trúc thư mục `src/`

- `src/api/axiosClient.js` — Module gọi REST API có tự động đính kèm JWT Token.
- `src/components/layout/AdminLayout.jsx` — Khung giao diện Sidebar + Header dùng chung.
- `src/pages/` — Các trang chức năng:
  - `dashboard/` — Biểu đồ & số liệu thống kê.
  - `movies/` — CRUD Phim & Thể loại.
  - `showtimes/` — CRUD Rạp & Lịch chiếu.
  - `reviews/` — Kiểm duyệt đánh giá cộng đồng.
  - `users/` — Quản lý tài khoản & phân quyền.
  - `chatbot-logs/` — Giám sát log Chatbot AI.

## Khởi tạo Vite project (chạy ở Sprint 1)

```bash
npm create vite@latest . -- --template react
npm install
npm run dev
```
