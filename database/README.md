# CineMate Database (PostgreSQL 16)

Thư mục lưu toàn bộ mã SQL phục vụ đồng thời môn **Quản lý dự án CNTT** và **Cơ sở dữ liệu nâng cao**.

## Cấu trúc chạy tuần tự (Migrations & Seeds)

1. `migrations/01_schema_tables.sql` — Tạo ≥ 10 bảng chuẩn 3NF (`roles`, `users`, `genres`, `movies`, `movie_genres`, `cinemas`, `theaters`, `showtimes`, `reviews`, `review_votes`, `watchlist`, `chat_sessions`, `chat_messages`).
2. `migrations/02_indexes_fts.sql` — Tạo B-Tree Indexes và GIN Full-Text Search Index.
3. `migrations/03_triggers.sql` — Trigger tự động tính lại `avg_rating` và `review_count` khi có thay đổi trên bảng `reviews`.
4. `migrations/04_procedures_transactions.sql` — Stored Procedures & ACID Transactions.
5. `migrations/05_materialized_views.sql` — Materialized Views phục vụ Dashboard thống kê.
6. `seeds/01_seed_sample_data.sql` — Dữ liệu mẫu khởi tạo môi trường dev/test.

Khi chạy `docker compose up -d` ở thư mục gốc, PostgreSQL sẽ tự động nạp các file theo đúng thứ tự trên.
