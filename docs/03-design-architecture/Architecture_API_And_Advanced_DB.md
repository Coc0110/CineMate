# Kiến trúc Hệ thống, ERD 13 Bảng, CSDL Nâng cao & Đặc tả API — CineMate

## 1. Kiến trúc Tổng thể (System Architecture)

```mermaid
flowchart TB
    subgraph Clients["Tang Giao dien (Clients)"]
        Mobile["Flutter Android App (.apk) - Mobile User"]
        AdminWeb["React + Vite Web - Admin / Moderator"]
    end

    subgraph Backend["Tang Nghiep vu (FastAPI - Python)"]
        API["REST API v1 + Swagger (/docs)"]
        RBAC["JWT & RBAC (user, moderator, admin)"]
        Chat5L["Chatbot AI 5-Layer Pipeline"]
        LLM["Multi-Provider: Cache -> Gemini -> Groq -> DB Assistant"]
    end

    subgraph Database["Tang Du lieu (PostgreSQL 16)"]
        Tables["13 Bang chuan 3NF"]
        FTS["GIN Full-Text Search Indexes"]
        Triggers["Triggers (avg_rating, review_count, helpful_count)"]
        Procs["Stored Procedures (ACID)"]
        MVs["Materialized Views (Dashboard Stats)"]
    end

    Mobile -->|HTTPS JSON + Bearer JWT| API
    AdminWeb -->|HTTPS JSON + Bearer JWT| API
    API --> RBAC
    API --> Chat5L
    Chat5L --> LLM
    API --> Tables
    Chat5L -->|Layer 4 Tool Calling & Layer 5 Audit Log| Tables
```

---

## 2. Sơ đồ Quan hệ Thực thể (ERD — 13 Bảng Chuẩn 3NF)

```mermaid
erDiagram
    roles ||--o{ users : "phan quyen"
    users ||--o{ reviews : "viet"
    users ||--o{ review_votes : "binh chon"
    users ||--o{ watchlist : "luu"
    users ||--o{ chat_sessions : "mo"
    movies ||--o{ movie_genres : "co"
    genres ||--o{ movie_genres : "phan loai"
    movies ||--o{ showtimes : "chieu"
    movies ||--o{ reviews : "nhan"
    movies ||--o{ watchlist : "duoc luu"
    cinemas ||--o{ theaters : "so huu"
    theaters ||--o{ showtimes : "to chuc"
    reviews ||--o{ review_votes : "nhan"
    chat_sessions ||--o{ chat_messages : "chua"
```

---

## 3. Thuyết minh Kỹ thuật Cơ sở dữ liệu Nâng cao (PostgreSQL 16)

Toàn bộ mã nguồn SQL được lưu tại thư mục [`database/`](file:///d:/Github/CineMate/database/migrations/01_schema_tables.sql):

1. **Chuẩn hóa 3NF với 13 bảng (`01_schema_tables.sql`):**
   - `roles`, `users`, `genres`, `movies`, `movie_genres`, `cinemas`, `theaters`, `showtimes`, `reviews`, `review_votes`, `watchlist`, `chat_sessions`, `chat_messages`.
   - Ràng buộc `UNIQUE (movie_id, user_id)` ngăn spam mỗi người chỉ có 1 bài đánh giá chính thức trên mỗi phim; ràng buộc `CHECK (rating BETWEEN 1 AND 5)` và `CHECK (end_time > start_time)` đảm bảo tính toàn vẹn dữ liệu ở tầng DB.
2. **Đánh chỉ mục B-Tree & GIN Full-Text Search (`02_indexes_fts.sql`):**
   - `idx_movies_fts_gin` và `idx_reviews_fts_gin` sử dụng chỉ mục nghịch đảo `GIN` trên `to_tsvector('simple', ...)` giúp tìm kiếm nhanh theo tiêu đề phim, đạo diễn và nội dung mô tả.
   - Các B-Tree Composite Index (`idx_movies_status_rating`, `idx_showtimes_movie_start`, `idx_chat_messages_audit`) tối ưu các câu truy vấn lọc lịch chiếu và báo cáo kiểm toán AI.
3. **Triggers tự động đồng bộ thời gian thực (`03_triggers.sql`):**
   - `trg_reviews_sync_movie_stats`: Tự động tính lại `avg_rating` và `review_count` trên bảng `movies` sau mỗi lần `INSERT / UPDATE / DELETE` trên `reviews` (chỉ tính các bài có `status = 'approved'`).
   - `trg_review_votes_sync_count`: Tự động đồng bộ `helpful_count` trên bảng `reviews`.
4. **Stored Procedures & Giao dịch ACID (`04_procedures_transactions.sql`):**
   - `sp_submit_or_update_review`: Đảm bảo kiểm tra phim tồn tại, người dùng đang hoạt động và upsert review nguyên vẹn trong 1 giao dịch ACID.
   - `sp_moderate_review`: Kiểm tra đúng vai trò `moderator` hoặc `admin` trước khi chuyển trạng thái duyệt bài đánh giá.
   - `fn_search_movies_fts`: Hàm xếp hạng độ khớp văn bản (`ts_rank`).
5. **Materialized Views (`05_materialized_views.sql`):**
   - `mv_top_movies_stats`, `mv_rating_distribution`, `mv_chatbot_audit_daily` phục vụ Dashboard Admin tải nhanh biểu đồ mà không quét trực tiếp toàn bảng giao dịch.

---

## 4. Kiến trúc Chatbot AI 5 Lớp Kiểm soát Phạm vi

| Lớp | Tên lớp | Cơ chế thực thi trong Code |
| :---: | :--- | :--- |
| **Layer 1** | Input Validation & Guardrails | Chuẩn hóa chuỗi, chặn rỗng, chặn vượt quá `AI_MAX_INPUT_LENGTH` (500 ký tự), phát hiện Prompt Injection & chủ đề cấm (`guardrails.py`). |
| **Layer 2** | Domain System Prompt | Định hình vai trò trợ lý điện ảnh CineMate, chỉ dựa trên dữ liệu DB trả về để trả lời (`DOMAIN_SYSTEM_PROMPT`). |
| **Layer 3** | Intent Classification & Scope Check | Phân loại câu hỏi (`GREETING`, `MOVIE_SEARCH`, `SHOWTIME_LOOKUP`, `REVIEW_LOOKUP`, `MOVIE_RECOMMENDATION`, `OUT_OF_SCOPE`) và từ chối lịch sự câu hỏi ngoài điện ảnh (`intent_classifier.py`). |
| **Layer 4** | Database Tool Calling | Gọi hàm truy vấn thật vào DB: `search_movies`, `get_showtimes`, `get_top_reviews`, `recommend_movies` (`tools.py`). |
| **Layer 5** | Output Guardrail & Audit Logging | Lọc rò rỉ thông tin nhạy cảm (`sanitize_output`), ghi toàn bộ log (`intent`, `provider`, `tool_called`, `guardrail_blocked`, `block_reason`, `latency_ms`) vào bảng `chat_messages` (`orchestrator.py`). |

---

## 5. Danh mục REST API v1 (`/api/v1`)

| Nhóm | Method & Path | Quyền | Mô tả |
| :--- | :--- | :--- | :--- |
| System | `GET /api/v1/health` | Public | Kiểm tra trạng thái backend |
| Auth | `POST /api/v1/auth/register`, `POST /api/v1/auth/login` | Public | Đăng ký, đăng nhập nhận JWT Bearer |
| Auth | `GET /api/v1/auth/me` | Authenticated | Xem hồ sơ cá nhân |
| Users | `GET /api/v1/auth/users`, `PATCH /api/v1/auth/users/{id}` | Admin | Quản lý tài khoản & phân quyền |
| Movies | `GET /api/v1/genres`, `GET /api/v1/movies`, `GET /api/v1/movies/{id}` | Public | Tra cứu thể loại, lọc/tìm kiếm phim |
| Movies | `POST /api/v1/movies`, `PATCH /api/v1/movies/{id}`, `DELETE /api/v1/movies/{id}` | Admin | CRUD phim |
| Watchlist | `GET /api/v1/watchlist`, `POST/DELETE /api/v1/watchlist/{movie_id}` | Authenticated | Quản lý phim muốn xem |
| Showtimes | `GET /api/v1/cinemas`, `GET /api/v1/showtimes` | Public | Tra cứu rạp và lịch chiếu |
| Showtimes | `POST /api/v1/cinemas`, `POST /api/v1/theaters`, `POST/DELETE /api/v1/showtimes` | Admin | Quản lý cụm rạp, phòng chiếu, suất chiếu |
| Reviews | `GET /api/v1/movies/{id}/reviews` | Public | Xem đánh giá đã duyệt |
| Reviews | `POST /api/v1/movies/{id}/reviews`, `PATCH/DELETE /api/v1/reviews/{id}`, `POST /api/v1/reviews/{id}/vote` | Authenticated | Đăng, sửa, xóa và vote review |
| Moderation | `GET /api/v1/reviews/moderation/queue`, `PATCH /api/v1/reviews/{id}/moderate` | Mod / Admin | Kiểm duyệt bài đánh giá |
| Chatbot | `POST /api/v1/chatbot/ask`, `GET /api/v1/chatbot/sessions/{id}` | Public / Auth | Hỏi đáp trợ lý AI 5 lớp |
| Chatbot | `GET /api/v1/chatbot/logs` | Mod / Admin | Xem nhật ký kiểm toán AI |
| Stats | `GET /api/v1/stats/overview`, `top-movies`, `rating-distribution`, `chatbot-audit` | Mod / Admin | Số liệu biểu đồ Admin Dashboard |
