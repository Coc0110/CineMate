# CineMate — App Cộng đồng Đánh giá Phim & Lịch chiếu tích hợp Chatbot AI

Dự án tích hợp 3 học phần:
- Quản lý dự án Công nghệ thông tin (MAN104)
- Cơ sở dữ liệu nâng cao
- Lập trình trên thiết bị di động

## Tech Stack đã chốt

| Phân hệ | Công nghệ | Mục tiêu |
|---|---|---|
| **Backend API & AI** | Python FastAPI + SQLAlchemy + Pydantic | REST API, Swagger `/docs`, JWT RBAC, Chatbot AI 5 lớp + Tool Calling |
| **Database** | PostgreSQL 16 (qua Docker Compose) | ≥ 10 bảng chuẩn 3NF, B-Tree & GIN FTS Indexes, Triggers, Procedures, Materialized Views |
| **Mobile App** | Flutter (Dart) | Xuất file Android `.apk` cho Người xem phim & Reviewer |
| **Web Admin** | React (Vite) + TailwindCSS / Ant Design | Trang quản trị phim, lịch chiếu, duyệt review, Dashboard & Log AI |
| **Quản lý dự án** | Jira (`CIN`) + GitHub + MS Project | Đáp ứng bộ hồ sơ D01–D27, WBS, EVM, UAT & Biểu đồ Pareto |

## Sơ đồ cây thư mục Monorepo

```text
CineMate/
├── backend/                  # Python FastAPI REST API & Chatbot AI
│   ├── app/
│   │   ├── api/v1/           # Endpoints /api/v1
│   │   ├── core/             # Config, DB session, JWT & RBAC security
│   │   ├── models/           # SQLAlchemy ORM models
│   │   ├── schemas/          # Pydantic schemas
│   │   └── services/chatbot/ # 5-Layer Guardrails & Multi-Provider LLM
│   └── tests/                # Pytest suite
├── database/                 # PostgreSQL 16 Advanced DB scripts
│   ├── migrations/           # 01_schema_tables .. 05_materialized_views
│   └── seeds/                # 01_seed_sample_data.sql
├── mobile/                   # Flutter App (Android APK)
│   └── lib/
│       ├── core/             # API constants, HTTP client, Dark theme
│       ├── features/         # auth, movies, showtimes, reviews, chatbot
│       └── shared/widgets/   # UI components dùng chung
├── admin-web/                # React (Vite) Admin Portal
│   └── src/
│       ├── api/              # API client gắn JWT
│       ├── components/layout/# AdminLayout (Sidebar + Header)
│       └── pages/            # dashboard, movies, showtimes, reviews, users, chatbot-logs
├── docs/                     # Hồ sơ MAN104 (D01–D27)
│   ├── 01-initiation-survey/ # Charter, Khảo sát thực tế >= 15 người
│   ├── 02-planning-msproject/# MS Project, WBS, AON, RACI, EVM
│   ├── 03-design-architecture/# ERD, Kiến trúc, 5 lớp AI, Wireframe
│   ├── 04-testing-uat-pareto/# Test Plan, >= 30 test Chatbot, UAT, Pareto
│   └── 05-sprint-reports/    # Sprint Planning/Review/Retro & Burndown
└── docker-compose.yml        # PostgreSQL 16 local tự nạp migrations + seeds
```

## Quy ước Gitflow & Jira Key (`CIN`)
- `main`: Nhánh phát hành ổn định (tag `v0.1`, `v0.2`, `v1.0`).
- `develop`: Nhánh tích hợp chính.
- `feature/CIN-<id>-<mo-ta>`: Tách từ `develop`, tạo Pull Request vào `develop`.
- Format commit: `[CIN-<id>] <type>: <mô tả ngắn>` (ví dụ: `[CIN-2] feat: setup project directory structure`).
