# Kế hoạch Dự án 8 Tuần: WBS, Đường găng (AON/CPM), Jira Backlog & EVM — CineMate

**Môn học:** Quản lý dự án Công nghệ thông tin (MAN104)  
**Key Jira:** `CIN`  
**Thời gian thực hiện:** 8 tuần (Sprint 0 + Sprint 1, 2, 3 + Tuần 8 Phát hành & Bảo vệ)  
**Đội ngũ 3 thành viên:**
- **Bạn (`Coc0110` — Tech Lead & Scrum Master):** Kiến trúc hệ thống, PostgreSQL 16 nâng cao, Backend FastAPI + RBAC, Chatbot AI 5 lớp + Tool Calling, Git PR Review/Merge, MS Project / EVM.
- **Tiến (`tienmac12-glitch` — Mobile & ERD Dev):** Khảo sát người dùng Tuần 1 (PO–BA), Thiết kế ERD (13 bảng) & Seed Data, Wireframe Figma, Flutter Mobile App (APK), UAT trên thiết bị thật.
- **Lộc (`banhca09-creator` — Admin Web & QA/QC):** Admin Web React (Quản trị phim, rạp, suất chiếu, kiểm duyệt review, log Chatbot, Dashboard thống kê), Bộ test case (≥ 30 test Chatbot), Biểu đồ Pareto, Hồ sơ D01–D27, Video Demo.

---

## 1. Cấu trúc Phân rã Công việc (WBS — Work Breakdown Structure)

| Mã WBS | Gói công việc (Work Package) | Tuần | Phụ trách chính | Đầu ra (Deliverables) |
| :--- | :--- | :---: | :--- | :--- |
| **1.0** | **Sprint 0 — Khởi tạo & Khảo sát (Initiation)** | **Tuần 1** | | |
| 1.1 | Khảo sát nhu cầu thực tế ≥ 15–20 người dùng | T1 | Tiến (chính), Lộc | Bảng câu hỏi Google Form + Phân tích kết quả |
| 1.2 | Chốt phạm vi MVP, Setup GitHub Flow & Jira `CIN` | T1 | Bạn (`Coc0110`) | Monorepo, Branch Protection, CI check `develop -> main` |
| 1.3 | Lập WBS, Baseline MS Project & Tài liệu D01–D06 | T1 | Bạn, Lộc | Project Charter, WBS, MS Project Baseline |
| **2.0** | **Sprint 1 — CSDL Nâng cao, Auth & Core Catalog** | **Tuần 2–3** | | |
| 2.1 | Thiết kế ERD 13 bảng chuẩn 3NF & Script PostgreSQL 16 | T2 | Bạn, Tiến | `01_schema_tables.sql` .. `05_materialized_views.sql` |
| 2.2 | Wireframe Figma cho Mobile App & Admin Web | T2 | Tiến, Lộc | File Figma màn hình chính |
| 2.3 | REST API Auth/JWT/RBAC 3 vai trò + CRUD Phim & Lịch chiếu | T2–T3 | Bạn (`Coc0110`) | FastAPI v1 `/auth`, `/movies`, `/cinemas`, `/showtimes` |
| 2.4 | Mobile App (Splash, Login, Home Phim, Chi tiết & Lịch chiếu) | T3 | Tiến | Flutter Screens + kết nối API, tag `v0.1` |
| **3.0** | **Sprint 2 — Cộng đồng Review, Kiểm duyệt & Admin Web** | **Tuần 4–5** | | |
| 3.1 | API Review, Trigger tính điểm TB, Vote hữu ích & Moderation | T4 | Bạn (`Coc0110`) | `/movies/{id}/reviews`, `/reviews/{id}/moderate` |
| 3.2 | Mobile App (Viết Review, Watchlist, Lọc lịch chiếu theo rạp) | T4–T5 | Tiến | Hoàn thiện tính năng cộng đồng trên Mobile |
| 3.3 | Admin Web React (Quản lý Phim, Rạp, Suất chiếu & Duyệt Review) | T4–T5 | Lộc | Dashboard CRUD + Kiểm duyệt nội dung, tag `v0.2` |
| **4.0** | **Sprint 3 — Chatbot AI 5 Lớp, Thống kê & UAT Thực tế** | **Tuần 6–7** | | |
| 4.1 | Pipeline Chatbot AI 5 lớp + Tool Calling + Multi-Provider + Log | T6 | Bạn (`Coc0110`) | `/chatbot/ask`, `/chatbot/logs`, `/stats/*` |
| 4.2 | Tích hợp màn hình Chat AI trên Mobile & Audit Log trên Admin Web | T6–T7 | Tiến, Lộc | UI Chat AI Mobile + Trang thống kê Admin |
| 4.3 | Kiểm thử 30+ test case Chatbot, UAT ≥ 15 người & Biểu đồ Pareto | T7 | Lộc, Tiến, Bạn | Báo cáo Test, Biểu đồ Pareto lỗi, Build APK |
| **5.0** | **Phát hành & Bảo vệ Đồ án (Release & Closure)** | **Tuần 8** | | |
| 5.1 | Đóng gói `CineMate-v1.0.apk`, Deploy Backend & Admin Web | T8 | Bạn, Tiến, Lộc | Tag `v1.0`, Link Demo, APK hoàn chỉnh |
| 5.2 | Hoàn thiện bộ hồ sơ D01–D27, EVM cuối kỳ & Slide thuyết trình | T8 | Cả nhóm | Bộ hồ sơ MAN104 & Bảo vệ trước Hội đồng |

---

## 2. Sơ đồ Mạng AON & Đường găng (Critical Path Method)

```mermaid
flowchart LR
    A["1.1-1.3 Khoi tao & Khao sat (T1)"] --> B["2.1 Schema PostgreSQL 16 (T2)"]
    A --> C["2.2 Wireframe Figma (T2)"]
    B --> D["2.3 API Auth, Movies & Showtimes (T2-T3)"]
    C --> E["2.4 Mobile Core UI (T3)"]
    D --> E
    D --> F["3.1 API Reviews & Trigger (T4)"]
    F --> G["3.2-3.3 Mobile Review & Admin Web (T4-T5)"]
    F --> H["4.1 Chatbot AI 5 lop & Stats API (T6)"]
    G --> I["4.2 Tich hop Chat UI & Audit Log (T6-T7)"]
    H --> I
    I --> J["4.3 UAT Thuc te & Pareto (T7)"]
    J --> K["5.1-5.2 Release v1.0 & Bao ve (T8)"]
```

**Đường găng (Critical Path):** `1.1–1.3 (T1) -> 2.1 (T2) -> 2.3 (T2–T3) -> 3.1 (T4) -> 4.1 (T6) -> 4.2 (T6–T7) -> 4.3 (T7) -> 5.1–5.2 (T8)`. Tổng thời gian dự án = **8 tuần**, độ dự trữ trên đường găng `Slack = 0`.

---

## 3. Phân công Jira Backlog Gợi ý (`CIN-1` → `CIN-24`)

| Sprint | Key | Đầu việc | Assignee | Story Points |
| :--- | :--- | :--- | :--- | :---: |
| Sprint 0 | `CIN-1` | Khởi tạo cấu trúc Monorepo & GitHub Branch Protection | Bạn | 3 |
| Sprint 0 | `CIN-2` | Khảo sát nhu cầu người dùng thực tế (Google Form ≥ 15 mẫu) | Tiến | 5 |
| Sprint 0 | `CIN-3` | Lập Baseline WBS, AON, EVM & D01–D06 | Lộc / Bạn | 3 |
| Sprint 1 | `CIN-4` | Thiết kế ERD 13 bảng & viết script PostgreSQL 16 (`01..05`) | Bạn + Tiến | 8 |
| Sprint 1 | `CIN-5` | Thiết kế Wireframe Figma Mobile + Admin Web | Tiến + Lộc | 5 |
| Sprint 1 | `CIN-6` | Backend API Auth JWT + RBAC 3 vai trò (`user`, `moderator`, `admin`) | Bạn | 5 |
| Sprint 1 | `CIN-7` | Backend API Movies, Genres, Cinemas, Showtimes + FTS | Bạn | 5 |
| Sprint 1 | `CIN-8` | Flutter Mobile: Auth, Trang chủ Phim, Chi tiết & Lịch chiếu | Tiến | 8 |
| Sprint 2 | `CIN-9` | Backend API Reviews, Helpful Vote & Moderation Queue | Bạn | 5 |
| Sprint 2 | `CIN-10` | Admin Web React: Layout + CRUD Phim & Lịch chiếu | Lộc | 8 |
| Sprint 2 | `CIN-11` | Flutter Mobile: Đăng Review, Watchlist & Profile | Tiến | 5 |
| Sprint 2 | `CIN-12` | Admin Web React: Màn hình Kiểm duyệt Review (Mod/Admin) | Lộc | 5 |
| Sprint 3 | `CIN-13` | Backend Chatbot AI 5 lớp + Tool Calling + Multi-Provider + Log | Bạn | 8 |
| Sprint 3 | `CIN-14` | Backend Stats API (`/stats/overview`, `top-movies`, `rating-distribution`) | Bạn | 5 |
| Sprint 3 | `CIN-15` | Flutter Mobile: Màn hình Chatbot AI & xử lý từ chối ngoài phạm vi | Tiến | 5 |
| Sprint 3 | `CIN-16` | Admin Web React: Dashboard biểu đồ thống kê & Log Chatbot | Lộc | 5 |
| Sprint 3 | `CIN-17` | Viết & chạy ≥ 30 test case Chatbot + UAT ≥ 15 người + Pareto | Lộc + Tiến | 8 |
| Release | `CIN-18` | Build APK `v1.0`, Deploy Backend/Admin & Hồ sơ D01–D27 | Cả nhóm | 5 |

---

## 4. Khung Theo dõi Giá trị Đạt được (EVM — Earned Value Management)

- **Tổng ngân sách dự kiến (BAC — Budget at Completion):** `100 Story Points` (tương đương `240 giờ công` trong 8 tuần: 3 người × 10 giờ/tuần × 8 tuần).
- **Kế hoạch giải ngân (PV — Planned Value) theo mốc Sprint:**
  - Hết Sprint 0 (Tuần 1): `PV = 11 SP` (11%)
  - Hết Sprint 1 (Tuần 3): `PV = 42 SP` (42%)
  - Hết Sprint 2 (Tuần 5): `PV = 68 SP` (68%)
  - Hết Sprint 3 (Tuần 7): `PV = 95 SP` (95%)
  - Hết Tuần 8: `PV = 100 SP` (100%)
- **Công thức kiểm soát hàng tuần tại Sprint Review:**
  - `CV = EV - AC` (Chênh lệch chi phí/công sức; `CV >= 0` là đạt)
  - `SV = EV - PV` (Chênh lệch tiến độ; `SV >= 0` là đúng/vượt tiến độ)
  - `CPI = EV / AC` (`>= 1.0` là hiệu quả)
  - `SPI = EV / PV` (`>= 1.0` là đúng tiến độ)
