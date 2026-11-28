# Backend API & Chatbot AI (Python FastAPI)

Phụ trách chính: Tech Lead (9đ).
Bao gồm REST API, tài liệu Swagger/OpenAPI (`/docs`), Auth/RBAC (3 vai trò: `user`, `moderator`, `admin`), và dịch vụ Chatbot AI (Multi-Provider Gemini/Groq + 5 lớp kiểm soát phạm vi + Tool Calling + Cache/Log).

## Cấu trúc thư mục `app/`

```text
backend/
├── app/
│   ├── main.py                 # Khởi tạo FastAPI, CORS, Swagger metadata
│   ├── core/
│   │   ├── config.py           # Đọc biến môi trường (.env)
│   │   ├── database.py         # Kết nối SQLAlchemy + SessionLocal
│   │   └── security.py         # JWT token, hash mật khẩu bcrypt, phân quyền RBAC
│   ├── models/                 # SQLAlchemy ORM models (>= 10 bảng)
│   ├── schemas/                # Pydantic request/response schemas
│   ├── api/v1/
│   │   └── router.py           # Gom router v1 (/api/v1/health, auth, movies, ...)
│   └── services/
│       └── chatbot/
│           ├── guardrails.py   # 5 lớp kiểm soát phạm vi Chatbot AI
│           └── llm_provider.py # Multi-Provider Gemini/Groq + FAQ Cache
├── tests/
│   └── test_health.py          # Unit tests (pytest)
├── .env.example
└── requirements.txt
```

## Chạy thử Backend local

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Mở trình duyệt: `http://localhost:8000/docs` để xem Swagger UI.
