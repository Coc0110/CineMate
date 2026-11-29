"""Script đồng bộ ảnh Poster, Trailer và phim thực tế từ TMDB API vào PostgreSQL."""

from __future__ import annotations

import re
import sys
import unicodedata
from datetime import date
from pathlib import Path

import httpx
from sqlalchemy import select

# Đảm bảo import được package `app` khi chạy trực tiếp từ `backend/` hoặc gốc repo
BACKEND_DIR = Path(__file__).resolve().parents[1]
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from app.core.config import settings
from app.core.database import SessionLocal
from app.models.movie import Genre, Movie

TMDB_BASE_URL = "https://api.themoviedb.org/3"
TMDB_IMAGE_BASE = "https://image.tmdb.org/t/p/w500"

# Ánh xạ genre_id của TMDB sang slug thể loại trong CineMate
TMDB_GENRE_TO_SLUG = {
    28: "hanh-dong",
    878: "sci-fi",
    18: "tam-ly",
    35: "hai-huoc",
    16: "hoat-hinh",
    27: "kinh-di",
    53: "kinh-di",
    10749: "tinh-cam",
    12: "phieu-luu",
}


def _slugify(text: str) -> str:
    """Chuyển tiêu đề phim thành slug ASCII sạch."""
    normalized = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode("ascii")
    cleaned = re.sub(r"[^a-zA-Z0-9]+", "-", normalized.lower()).strip("-")
    return cleaned or "movie"


def _build_headers() -> dict[str, str]:
    """Tạo header xác thực TMDB ưu tiên Bearer Read Access Token."""
    headers = {"Accept": "application/json"}
    if settings.TMDB_READ_ACCESS_TOKEN:
        headers["Authorization"] = f"Bearer {settings.TMDB_READ_ACCESS_TOKEN}"
    return headers


def _tmdb_get(client: httpx.Client, path: str, params: dict | None = None) -> dict:
    """Gọi TMDB GET endpoint kèm fallback api_key nếu chưa có token."""
    query = dict(params or {})
    if not settings.TMDB_READ_ACCESS_TOKEN and settings.TMDB_API_KEY:
        query["api_key"] = settings.TMDB_API_KEY
    resp = client.get(f"{TMDB_BASE_URL}{path}", headers=_build_headers(), params=query)
    resp.raise_for_status()
    return resp.json()


def _extract_trailer_url(videos_data: dict) -> str | None:
    """Lấy link YouTube Trailer đầu tiên nếu có."""
    for item in videos_data.get("results", []):
        if item.get("site") == "YouTube" and item.get("key"):
            if item.get("type") in ("Trailer", "Teaser"):
                return f"https://www.youtube.com/watch?v={item['key']}"
    return None


def _extract_director_and_cast(credits_data: dict) -> tuple[str, str]:
    """Trích xuất tên đạo diễn và top 4 diễn viên."""
    director = ""
    for crew in credits_data.get("crew", []):
        if crew.get("job") == "Director" and crew.get("name"):
            director = crew["name"]
            break
    cast_names = [c["name"] for c in credits_data.get("cast", [])[:4] if c.get("name")]
    return director, ", ".join(cast_names)


def sync_tmdb_movies(extra_limit: int = 8) -> None:
    """Cập nhật poster/trailer cho phim hiện có và nạp thêm phim thịnh hành từ TMDB."""
    if not settings.TMDB_READ_ACCESS_TOKEN and not settings.TMDB_API_KEY:
        raise RuntimeError("Thiếu TMDB_READ_ACCESS_TOKEN hoặc TMDB_API_KEY trong .env.")

    db = SessionLocal()
    try:
        genres_by_slug = {
            g.slug: g for g in db.execute(select(Genre)).scalars().all()
        }
        existing_movies = db.execute(select(Movie)).scalars().all()

        with httpx.Client(timeout=15.0) as client:
            # 1. Bổ sung poster & trailer cho các phim đang có trong DB
            updated_count = 0
            for movie in existing_movies:
                query_title = movie.original_title or movie.title
                search = _tmdb_get(
                    client,
                    "/search/movie",
                    {"query": query_title, "language": "vi-VN"},
                )
                results = search.get("results", [])
                if not results and movie.original_title and movie.original_title != movie.title:
                    search = _tmdb_get(
                        client,
                        "/search/movie",
                        {"query": movie.title, "language": "vi-VN"},
                    )
                    results = search.get("results", [])
                if not results:
                    continue

                hit = results[0]
                tmdb_id = hit["id"]
                details = _tmdb_get(
                    client,
                    f"/movie/{tmdb_id}",
                    {"language": "vi-VN", "append_to_response": "videos"},
                )
                poster_path = details.get("poster_path") or hit.get("poster_path")
                if poster_path and not movie.poster_url:
                    movie.poster_url = f"{TMDB_IMAGE_BASE}{poster_path}"
                trailer = _extract_trailer_url(details.get("videos", {}))
                if trailer and not movie.trailer_url:
                    movie.trailer_url = trailer
                if details.get("overview") and len(movie.synopsis) < 20:
                    movie.synopsis = details["overview"]
                updated_count += 1

            # 2. Nạp thêm phim đang chiếu mới từ TMDB (region VN)
            now_playing = _tmdb_get(
                client,
                "/movie/now_playing",
                {"language": "vi-VN", "region": "VN", "page": 1},
            )
            added_count = 0
            for item in now_playing.get("results", []):
                if added_count >= extra_limit:
                    break
                title = (item.get("title") or "").strip()
                original_title = (item.get("original_title") or title).strip()
                if not title or not item.get("poster_path"):
                    continue

                slug = _slugify(original_title or title)
                exists = db.execute(select(Movie).where(Movie.slug == slug)).scalar_one_or_none()
                if exists is not None:
                    continue

                details = _tmdb_get(
                    client,
                    f"/movie/{item['id']}",
                    {"language": "vi-VN", "append_to_response": "credits,videos"},
                )
                director, cast_members = _extract_director_and_cast(details.get("credits", {}))
                runtime = int(details.get("runtime") or 110)
                rel_raw = details.get("release_date")
                rel_date = date.fromisoformat(rel_raw) if rel_raw else None
                overview = (details.get("overview") or item.get("overview") or "").strip()
                if not overview:
                    overview = f"Tác phẩm điện ảnh {title} hiện đang được trình chiếu tại các cụm rạp."

                mapped_genres: list[Genre] = []
                seen_slugs: set[str] = set()
                for g in details.get("genres", []):
                    slug_match = TMDB_GENRE_TO_SLUG.get(g.get("id"))
                    if slug_match and slug_match in genres_by_slug and slug_match not in seen_slugs:
                        mapped_genres.append(genres_by_slug[slug_match])
                        seen_slugs.add(slug_match)
                if not mapped_genres and "tam-ly" in genres_by_slug:
                    mapped_genres.append(genres_by_slug["tam-ly"])

                vote_avg = float(details.get("vote_average") or 7.5)
                # Quy đổi nhẹ thang 10 của TMDB sang thang 5 của CineMate
                rating_5 = round(max(3.0, min(5.0, vote_avg / 2.0)), 2)

                new_movie = Movie(
                    title=title,
                    original_title=original_title,
                    slug=slug,
                    synopsis=overview,
                    director=director or "Đang cập nhật",
                    cast_members=cast_members or "Đang cập nhật",
                    duration_minutes=max(60, runtime),
                    release_date=rel_date,
                    poster_url=f"{TMDB_IMAGE_BASE}{item['poster_path']}",
                    trailer_url=_extract_trailer_url(details.get("videos", {})),
                    age_rating="T13",
                    status="now_showing",
                    avg_rating=rating_5,
                    review_count=int(details.get("vote_count") or 0),
                )
                new_movie.genres = mapped_genres
                db.add(new_movie)
                added_count += 1

            db.commit()
            print(
                f"TMDB Sync complete: updated_existing={updated_count}, added_new={added_count}"
            )
    finally:
        db.close()


if __name__ == "__main__":
    sync_tmdb_movies()
