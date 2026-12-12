"""Kiểm thử các hàm lọc tiêu đề TMDB và bóc tách tin tức RSS trong scripts/sync_tmdb.py."""

from scripts.sync_tmdb import (
    _extract_rss_image,
    _is_cinema_article,
    _is_readable_title,
    _strip_html,
)


def test_is_readable_title_filters_foreign_scripts() -> None:
    assert _is_readable_title("Avengers: Ngày Tận Thế") is True
    assert _is_readable_title("Dune: Hành Tinh Cát - Phần Ba") is True
    assert _is_readable_title("Đào, Phở và Piano") is True

    # Chữ Thái / Nhật / Hàn / rỗng không hiển thị thô lên app Việt
    assert _is_readable_title("คุณยายวรนาฏ") is False
    assert _is_readable_title("ゴジラ-0.0") is False
    assert _is_readable_title("") is False
    assert _is_readable_title("   ") is False


def test_rss_helpers_clean_html_and_match_cinema() -> None:
    raw = '<a href="https://vnexpress.net"><img src="https://i1.vnecdn.net/cover.jpg" ></a><br>Bom tấn phòng vé đạt doanh thu kỷ lục.'
    assert _extract_rss_image(raw) == "https://i1.vnecdn.net/cover.jpg"
    assert _strip_html(raw) == "Bom tấn phòng vé đạt doanh thu kỷ lục."

    assert _is_cinema_article("5 điều cần biết trước khi xem Avengers", "Bom tấn ngoài rạp") is True
    assert _is_cinema_article("Show thời trang cuối tuần", "Sự kiện âm nhạc ngoài trời") is False
    assert _is_cinema_article("'Nữ hoàng gợi cảm Đài Loan' muốn ly hôn", "Diễn viên chia sẻ chuyện đời tư") is False
