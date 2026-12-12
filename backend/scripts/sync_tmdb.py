"""Script đồng bộ phim thực tế tại Việt Nam từ TMDB API, lọc dữ liệu cũ/lỗi và kéo Tin điện ảnh RSS vào PostgreSQL."""

from __future__ import annotations

from datetime import date, datetime, timedelta, timezone
from email.utils import parsedate_to_datetime
import html
from pathlib import Path
import re
import sys
import unicodedata
import xml.etree.ElementTree as ET

import httpx
from sqlalchemy import select

# Đảm bảo import được package `app` khi chạy trực tiếp từ `backend/` hoặc gốc repo
BACKEND_DIR = Path(__file__).resolve().parents[1]
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from app.core.config import settings
from app.core.database import SessionLocal
from app.models.article import Article
from app.models.cinema import Showtime, Theater
from app.models.movie import Genre, Movie

TMDB_BASE_URL = "https://api.themoviedb.org/3"
TMDB_IMAGE_BASE = "https://image.tmdb.org/t/p/w500"
VNEXPRESS_ENTERTAINMENT_RSS = "https://vnexpress.net/rss/giai-tri.rss"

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

_LATIN_CHAR_RE = re.compile(r"[A-Za-zÀ-ỹ]")
_NON_READABLE_SCRIPT_RE = re.compile(
    r"[\u0E00-\u0E7F\u3040-\u30FF\u4E00-\u9FFF\uAC00-\uD7AF\u0900-\u097F]"
)
_HTML_TAG_RE = re.compile(r"<[^>]+>")
_IMG_SRC_RE = re.compile(r'<img[^>]+src=["\']([^"\']+)["\']', re.IGNORECASE)

CINEMA_RSS_KEYWORDS = (
    "phim",
    "rạp",
    "điện ảnh",
    "bom tấn",
    "avengers",
    "dune",
    "oscar",
    "phòng vé",
    "doanh thu",
    "đạo diễn",
    "công chiếu",
    "trailer",
    "hoạt hình",
)

CINEMA_RSS_EXCLUDE_KEYWORDS = (
    "ly hôn",
    "bạo bệnh",
    "thời trang",
    "concert",
    "icontent",
    "tôn dáng",
    "nguôi ngoai",
    "ảnh lịch",
)

REALISTIC_SHOWTIME_SLOTS = (
    (10, 15),
    (13, 30),
    (16, 45),
    (19, 15),
    (21, 30),
)


def _slugify(text: str) -> str:
    """Chuyển tiêu đề phim/bài viết thành slug ASCII sạch."""
    normalized = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode("ascii")
    cleaned = re.sub(r"[^a-zA-Z0-9]+", "-", normalized.lower()).strip("-")
    return cleaned or "movie"


def _is_readable_title(title: str | None) -> bool:
    """Kiểm tra tiêu đề hợp lệ (có chữ Latin/tiếng Việt, không chứa chữ Thái/Nhật/Hàn/Hindi)."""
    if not title:
        return False
    cleaned = title.strip()
    if len(cleaned) < 2:
        return False
    if _NON_READABLE_SCRIPT_RE.search(cleaned):
        return False
    return bool(_LATIN_CHAR_RE.search(cleaned))


def _strip_html(raw_html: str | None) -> str:
    """Loại bỏ thẻ HTML và decode entity từ RSS description."""
    if not raw_html:
        return ""
    text = _HTML_TAG_RE.sub(" ", html.unescape(raw_html))
    return re.sub(r"\s+", " ", text).strip()


def _extract_rss_image(raw_html: str | None) -> str | None:
    """Trích xuất URL ảnh bìa từ thẻ `<img>` trong mô tả RSS nếu có."""
    if not raw_html:
        return None
    match = _IMG_SRC_RE.search(raw_html)
    return match.group(1).strip() if match else None


def _is_cinema_article(title: str, summary: str) -> bool:
    """Lọc tin tức đúng chủ đề phim/rạp/điện ảnh, loại bỏ tin showbiz đời tư."""
    haystack = f"{title} {summary}".lower()
    if any(bad in haystack for bad in CINEMA_RSS_EXCLUDE_KEYWORDS):
        return False
    return any(kw in haystack for kw in CINEMA_RSS_KEYWORDS)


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


def _resolve_clean_title(
    client: httpx.Client, tmdb_id: int, vi_title: str, en_details: dict | None = None
) -> tuple[str, dict | None]:
    """Giữ tên tiếng Việt chuẩn hoặc fallback sang tên tiếng Anh nếu TMDB chưa dịch khỏi chữ bản địa."""
    if _is_readable_title(vi_title):
        return vi_title.strip(), en_details
    details_en = en_details or _tmdb_get(client, f"/movie/{tmdb_id}", {"language": "en-US"})
    en_title = (details_en.get("title") or "").strip()
    if _is_readable_title(en_title):
        return en_title, details_en
    return "", details_en


def _fetch_tmdb_pages(
    client: httpx.Client, endpoint: str, max_items: int, max_pages: int = 3
) -> list[dict]:
    """Tải tối đa `max_pages` trang từ TMDB (`region=VN`, `language=vi-VN`)."""
    collected: list[dict] = []
    for page in range(1, max_pages + 1):
        data = _tmdb_get(
            client,
            endpoint,
            {"language": "vi-VN", "region": "VN", "page": page},
        )
        results = data.get("results", [])
        if not results:
            break
        collected.extend(results)
        total_pages = int(data.get("total_pages") or 1)
        if page >= total_pages or len(collected) >= max_items * 2:
            break
    return collected


def sync_rss_articles(client: httpx.Client, db, limit: int = 10) -> int:
    """Kéo tối đa `limit` bài viết điện ảnh thật từ RSS VnExpress vào bảng articles."""
    try:
        resp = client.get(VNEXPRESS_ENTERTAINMENT_RSS, timeout=12.0)
        resp.raise_for_status()
        root = ET.fromstring(resp.text)
    except Exception as exc:
        print(f"RSS sync skipped ({exc})")
        return 0

    added = 0
    for item in root.findall("./channel/item"):
        if added >= limit:
            break
        title = html.unescape((item.findtext("title") or "").strip())
        raw_desc = item.findtext("description") or ""
        summary = _strip_html(raw_desc)
        link = (item.findtext("link") or "").strip()
        if not title or not _is_cinema_article(title, summary):
            continue

        slug = f"rss-{_slugify(title)[:180]}"
        exists = db.execute(select(Article.id).where(Article.slug == slug)).scalar_one_or_none()
        if exists is not None:
            continue

        pub_raw = item.findtext("pubDate")
        published_at = datetime.now(timezone.utc)
        if pub_raw:
            try:
                published_at = parsedate_to_datetime(pub_raw)
                if published_at.tzinfo is None:
                    published_at = published_at.replace(tzinfo=timezone.utc)
            except Exception:
                pass

        content_parts = [summary or title]
        if link:
            content_parts.append(f"Nguồn tin chính thức: {link}")

        db.add(
            Article(
                title=title[:220],
                slug=slug,
                category="news",
                summary=summary or title,
                content="\n\n".join(content_parts),
                cover_url=_extract_rss_image(raw_desc),
                author_name="VnExpress Giải Trí",
                view_count=120,
                published_at=published_at,
            )
        )
        added += 1
    return added


def sync_tmdb_movies(
    now_playing_limit: int = 40,
    upcoming_limit: int = 20,
    sync_rss: bool = True,
    purge_stale: bool = True,
) -> None:
    """Đồng bộ phim Đang chiếu & Sắp chiếu thật tại VN từ TMDB, xóa phim cũ không còn chiếu và đồng bộ RSS."""
    if not settings.TMDB_READ_ACCESS_TOKEN and not settings.TMDB_API_KEY:
        raise RuntimeError("Thiếu TMDB_READ_ACCESS_TOKEN hoặc TMDB_API_KEY trong .env.")

    db = SessionLocal()
    try:
        genres_by_slug = {g.slug: g for g in db.execute(select(Genre)).scalars().all()}
        now_utc = datetime.now(timezone.utc)
        today_midnight = now_utc.replace(hour=0, minute=0, second=0, microsecond=0)

        with httpx.Client(timeout=15.0) as client:
            active_slugs: set[str] = set()
            active_now_showing: list[Movie] = []
            added_count = 0
            updated_count = 0
            skipped_count = 0

            feeds = [
                ("/movie/now_playing", "now_showing", now_playing_limit),
                ("/movie/upcoming", "coming_soon", upcoming_limit),
            ]

            for endpoint, target_status, limit_for_feed in feeds:
                items = _fetch_tmdb_pages(client, endpoint, max_items=limit_for_feed)
                feed_processed = 0
                for item in items:
                    if feed_processed >= limit_for_feed:
                        break
                    poster_path = item.get("poster_path")
                    if not poster_path:
                        skipped_count += 1
                        continue

                    tmdb_id = int(item["id"])
                    raw_vi_title = (item.get("title") or "").strip()
                    clean_title, en_details = _resolve_clean_title(client, tmdb_id, raw_vi_title)
                    if not clean_title:
                        skipped_count += 1
                        continue

                    raw_orig = (item.get("original_title") or clean_title).strip()
                    clean_orig = raw_orig if _is_readable_title(raw_orig) else clean_title
                    slug = _slugify(clean_orig or clean_title)
                    if slug == "movie":
                        slug = f"{_slugify(clean_title)}-{tmdb_id}"
                    if slug in active_slugs:
                        continue

                    details = _tmdb_get(
                        client,
                        f"/movie/{tmdb_id}",
                        {"language": "vi-VN", "append_to_response": "credits,videos"},
                    )
                    director, cast_members = _extract_director_and_cast(details.get("credits", {}))
                    runtime = max(60, int(details.get("runtime") or 110))
                    rel_raw = details.get("release_date") or item.get("release_date")
                    rel_date = date.fromisoformat(rel_raw) if rel_raw else None

                    overview = (details.get("overview") or item.get("overview") or "").strip()
                    if not overview and en_details:
                        overview = (en_details.get("overview") or "").strip()
                    if not overview:
                        overview = f"Tác phẩm điện ảnh {clean_title} cập nhật từ TMDB Việt Nam."

                    trailer = _extract_trailer_url(details.get("videos", {}))
                    poster_url = f"{TMDB_IMAGE_BASE}{poster_path}"
                    raw_vote_count = int(details.get("vote_count") or item.get("vote_count") or 0)
                    raw_vote_avg = float(details.get("vote_average") or item.get("vote_average") or 0.0)
                    # Phim chưa khởi chiếu (coming_soon) hoặc chưa có lượt đánh giá thật -> không gắn sao giả
                    if target_status == "coming_soon" or raw_vote_count <= 0 or raw_vote_avg <= 0:
                        rating_5 = 0.0
                        vote_count = 0
                    else:
                        rating_5 = round(max(1.0, min(5.0, raw_vote_avg / 2.0)), 2)
                        vote_count = raw_vote_count

                    mapped_genres: list[Genre] = []
                    seen_genre_slugs: set[str] = set()
                    for g in details.get("genres", []):
                        slug_match = TMDB_GENRE_TO_SLUG.get(g.get("id"))
                        if slug_match and slug_match in genres_by_slug and slug_match not in seen_genre_slugs:
                            mapped_genres.append(genres_by_slug[slug_match])
                            seen_genre_slugs.add(slug_match)
                    if not mapped_genres and "tam-ly" in genres_by_slug:
                        mapped_genres.append(genres_by_slug["tam-ly"])

                    existing = db.execute(select(Movie).where(Movie.slug == slug)).scalar_one_or_none()
                    if existing is None:
                        movie = Movie(
                            title=clean_title,
                            original_title=clean_orig,
                            slug=slug,
                            synopsis=overview,
                            director=director or "Đang cập nhật",
                            cast_members=cast_members or "Đang cập nhật",
                            duration_minutes=runtime,
                            release_date=rel_date,
                            poster_url=poster_url,
                            trailer_url=trailer,
                            age_rating="T13",
                            status=target_status,
                            avg_rating=rating_5,
                            review_count=vote_count,
                        )
                        movie.genres = mapped_genres
                        db.add(movie)
                        db.flush()
                        added_count += 1
                    else:
                        existing.title = clean_title
                        existing.original_title = clean_orig
                        existing.status = target_status
                        existing.poster_url = poster_url
                        if trailer:
                            existing.trailer_url = trailer
                        if rel_date:
                            existing.release_date = rel_date
                        if len(existing.synopsis or "") < 20:
                            existing.synopsis = overview
                        if target_status == "coming_soon":
                            existing.avg_rating = 0.0
                            existing.review_count = 0
                        else:
                            existing.avg_rating = rating_5
                            existing.review_count = vote_count
                        movie = existing
                        updated_count += 1

                    active_slugs.add(slug)
                    if target_status == "now_showing":
                        active_now_showing.append(movie)
                    feed_processed += 1

            # Xóa hẳn phim cũ/phim mẫu không còn trong danh sách chiếu rạp VN của TMDB
            purged_count = 0
            if purge_stale and active_slugs:
                all_db_movies = db.execute(select(Movie)).scalars().all()
                for m in all_db_movies:
                    if m.slug not in active_slugs:
                        db.delete(m)
                        purged_count += 1
                if purged_count:
                    db.flush()

            # Sinh khung giờ chiếu thực tế 4 ngày tới cho phim now_showing chưa có suất chiếu tương lai
            theaters = db.execute(select(Theater)).scalars().all()
            created_showtimes = 0
            if theaters and active_now_showing:
                for m_idx, movie in enumerate(active_now_showing):
                    has_future_slot = (
                        db.execute(
                            select(Showtime.id)
                            .where(
                                Showtime.movie_id == movie.id,
                                Showtime.is_active.is_(True),
                                Showtime.start_time >= now_utc,
                            )
                            .limit(1)
                        ).scalar_one_or_none()
                        is not None
                    )
                    if has_future_slot:
                        continue

                    for day_offset in range(4):
                        for s_idx in range(2):
                            theater = theaters[(m_idx + day_offset + s_idx) % len(theaters)]
                            hh, mm = REALISTIC_SHOWTIME_SLOTS[
                                (m_idx + day_offset + s_idx) % len(REALISTIC_SHOWTIME_SLOTS)
                            ]
                            start = today_midnight + timedelta(
                                days=day_offset, hours=hh, minutes=mm
                            )
                            if start <= now_utc:
                                start = now_utc + timedelta(hours=2 + s_idx * 2)
                            db.add(
                                Showtime(
                                    movie_id=movie.id,
                                    theater_id=theater.id,
                                    start_time=start,
                                    end_time=start + timedelta(minutes=movie.duration_minutes),
                                    price=145000.0 if theater.hall_type == "IMAX" else 95000.0,
                                    language_format=f"{theater.hall_type} Phụ đề Việt",
                                    is_active=True,
                                )
                            )
                            created_showtimes += 1

            rss_added = sync_rss_articles(client, db, limit=10) if sync_rss else 0

            db.commit()
            print(
                f"TMDB Sync complete: added={added_count}, updated={updated_count}, "
                f"purged={purged_count}, skipped={skipped_count}, "
                f"showtimes_created={created_showtimes}, rss_articles={rss_added}"
            )
    finally:
        db.close()


if __name__ == "__main__":
    sync_tmdb_movies()
