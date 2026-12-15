"""Endpoints Sơ đồ ghế, Combo bắp nước, Voucher và Đặt vé E-Ticket chuẩn Moveek."""

import json
import secrets
from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload
from fastapi import APIRouter, Depends, HTTPException, status

from app.api.deps import get_current_user
from app.core.database import get_db
from app.core.security import UserRole
from app.models.booking import Booking
from app.models.cinema import Showtime, Theater
from app.models.user import User
from app.schemas.booking import (
    BookedComboOut,
    BookingCreateIn,
    BookingOut,
    ComboItemOut,
    SeatMapOut,
    VoucherInfoOut,
)

router = APIRouter(tags=["Bookings & Seats"])

SEAT_ROWS = ["A", "B", "C", "D", "E", "F", "G", "H"]
SEAT_COLS = 10
VIP_ROWS = ["D", "E", "F"]
COUPLE_ROWS = ["H"]
VIP_SURCHARGE = 15000.0
COUPLE_SURCHARGE = 30000.0

CONCESSION_COMBOS: list[ComboItemOut] = [
    ComboItemOut(
        id="combo_solo",
        name="Combo Solo Bắp Ngọt",
        description="1 Bắp lớn vị Caramel/Phô mai + 1 Nước ngọt 32oz",
        price=79000.0,
    ),
    ComboItemOut(
        id="combo_couple",
        name="Combo Couple Sweetbox",
        description="1 Bắp lớn + 2 Nước ngọt 32oz tặng kèm topping bơ",
        price=139000.0,
    ),
    ComboItemOut(
        id="combo_family",
        name="Combo Gia Đình CineMate",
        description="2 Bắp lớn + 4 Nước ngọt 32oz + 1 Khoai tây lắc",
        price=219000.0,
    ),
]
_COMBOS_BY_ID = {c.id: c for c in CONCESSION_COMBOS}

DEMO_VOUCHERS: list[VoucherInfoOut] = [
    VoucherInfoOut(
        code="CINEMATE20",
        discount_percent=20,
        description="Giảm 20% tổng hóa đơn cho thành viên CineMate",
    ),
    VoucherInfoOut(
        code="MOVEEK15",
        discount_percent=15,
        description="Ưu đãi 15% đặt vé online cuối tuần",
    ),
    VoucherInfoOut(
        code="STUDENT10",
        discount_percent=10,
        description="Đồng giá HSSV — giảm thêm 10%",
    ),
]
_VOUCHERS_BY_CODE = {v.code: v for v in DEMO_VOUCHERS}


def _valid_seat_codes() -> set[str]:
    return {f"{row}{col}" for row in SEAT_ROWS for col in range(1, SEAT_COLS + 1)}


def _sample_booked_seats(showtime_id: int) -> set[str]:
    """Sinh 5 ghế đã đặt mẫu cố định theo showtime_id để sơ đồ phòng luôn sinh động."""
    offset = showtime_id % 3
    return {
        f"B{3 + offset}",
        f"C{4 + offset}",
        f"C{5 + offset}",
        f"E{5 + offset}",
        f"E{6 + offset}",
    }


def _get_all_booked_seats(db: Session, showtime_id: int) -> list[str]:
    occupied = set(_sample_booked_seats(showtime_id))
    confirmed_rows = db.execute(
        select(Booking.seats_json).where(
            Booking.showtime_id == showtime_id,
            Booking.status == "confirmed",
        )
    ).scalars().all()
    for raw_json in confirmed_rows:
        try:
            seats = json.loads(raw_json)
            if isinstance(seats, list):
                occupied.update(str(s).upper() for s in seats)
        except json.JSONDecodeError:
            continue
    return sorted(occupied)


def _seat_price(base_price: float, seat_code: str) -> float:
    row = seat_code[0].upper()
    if row in COUPLE_ROWS:
        return base_price + COUPLE_SURCHARGE
    if row in VIP_ROWS:
        return base_price + VIP_SURCHARGE
    return base_price


def _load_showtime(db: Session, showtime_id: int) -> Showtime:
    st = (
        db.execute(
            select(Showtime)
            .options(
                joinedload(Showtime.movie),
                joinedload(Showtime.theater).joinedload(Theater.cinema),
            )
            .where(Showtime.id == showtime_id)
        )
        .unique()
        .scalar_one_or_none()
    )
    if st is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Không tìm thấy suất chiếu yêu cầu.",
        )
    return st


def _to_booking_out(booking: Booking) -> BookingOut:
    st = booking.showtime
    seats = json.loads(booking.seats_json) if booking.seats_json else []
    raw_combos = json.loads(booking.combos_json) if booking.combos_json else []
    combos = [BookedComboOut(**c) for c in raw_combos]
    return BookingOut(
        id=booking.id,
        booking_code=booking.booking_code,
        showtime_id=booking.showtime_id,
        movie_id=st.movie_id,
        movie_title=st.movie.title,
        movie_poster_url=st.movie.poster_url,
        cinema_name=st.theater.cinema.name,
        theater_name=st.theater.name,
        start_time=st.start_time,
        language_format=st.language_format,
        seats=[str(s) for s in seats],
        combos=combos,
        voucher_code=booking.voucher_code,
        discount_amount=float(booking.discount_amount),
        total_amount=float(booking.total_amount),
        payment_method=booking.payment_method,
        status=booking.status,
        created_at=booking.created_at,
    )


@router.get("/showtimes/{showtime_id}/seats", response_model=SeatMapOut)
def get_showtime_seat_map(
    showtime_id: int,
    db: Session = Depends(get_db),
) -> SeatMapOut:
    """Lấy sơ đồ ghế, danh sách ghế đã có người đặt, combo bắp nước và voucher."""
    st = _load_showtime(db, showtime_id)
    return SeatMapOut(
        showtime_id=st.id,
        movie_title=st.movie.title,
        cinema_name=st.theater.cinema.name,
        theater_name=st.theater.name,
        start_time=st.start_time,
        base_price=float(st.price),
        vip_surcharge=VIP_SURCHARGE,
        couple_surcharge=COUPLE_SURCHARGE,
        rows=SEAT_ROWS,
        cols=SEAT_COLS,
        vip_rows=VIP_ROWS,
        couple_rows=COUPLE_ROWS,
        booked_seats=_get_all_booked_seats(db, st.id),
        combos=CONCESSION_COMBOS,
        vouchers=DEMO_VOUCHERS,
    )


@router.post("/bookings", response_model=BookingOut, status_code=status.HTTP_201_CREATED)
def create_booking(
    payload: BookingCreateIn,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> BookingOut:
    """Đặt vé xem phim kèm chọn ghế, combo bắp nước và mã giảm giá."""
    st = _load_showtime(db, payload.showtime_id)

    # Chuẩn hóa & kiểm tra mã ghế hợp lệ
    valid_codes = _valid_seat_codes()
    normalized_seats: list[str] = []
    seen_seats: set[str] = set()
    for raw in payload.seats:
        code = raw.strip().upper()
        if code not in valid_codes:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Mã ghế '{raw}' không hợp lệ.",
            )
        if code not in seen_seats:
            seen_seats.add(code)
            normalized_seats.append(code)

    if not normalized_seats:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Vui lòng chọn ít nhất 1 ghế.",
        )

    # Kiểm tra trùng ghế đã đặt
    occupied = set(_get_all_booked_seats(db, st.id))
    conflicts = [s for s in normalized_seats if s in occupied]
    if conflicts:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"Ghế {', '.join(conflicts)} đã có người đặt. Vui lòng chọn ghế khác.",
        )

    # Tính tiền vé + combo
    base_price = float(st.price)
    ticket_total = sum(_seat_price(base_price, s) for s in normalized_seats)

    booked_combos: list[dict] = []
    combo_total = 0.0
    for item in payload.combos:
        combo = _COMBOS_BY_ID.get(item.id)
        if combo is None:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Không tìm thấy combo '{item.id}'.",
            )
        combo_total += combo.price * item.qty
        booked_combos.append(
            {
                "id": combo.id,
                "name": combo.name,
                "qty": item.qty,
                "price": combo.price,
            }
        )

    subtotal = ticket_total + combo_total

    # Kiểm tra và áp dụng voucher nếu có
    applied_code: str | None = None
    discount_amount = 0.0
    if payload.voucher_code and payload.voucher_code.strip():
        code_upper = payload.voucher_code.strip().upper()
        voucher = _VOUCHERS_BY_CODE.get(code_upper)
        if voucher is None:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Mã giảm giá '{code_upper}' không hợp lệ hoặc đã hết hạn.",
            )
        applied_code = voucher.code
        discount_amount = float(round(subtotal * voucher.discount_percent / 100.0))

    total_amount = max(0.0, subtotal - discount_amount)
    booking_code = f"CM-{secrets.token_hex(3).upper()}"

    booking = Booking(
        booking_code=booking_code,
        user_id=current_user.id,
        showtime_id=st.id,
        seats_json=json.dumps(normalized_seats),
        combos_json=json.dumps(booked_combos, ensure_ascii=False),
        voucher_code=applied_code,
        discount_amount=discount_amount,
        total_amount=total_amount,
        payment_method=payload.payment_method.strip().lower(),
        status="confirmed",
    )
    db.add(booking)
    db.commit()

    loaded = (
        db.execute(
            select(Booking)
            .options(
                joinedload(Booking.showtime).joinedload(Showtime.movie),
                joinedload(Booking.showtime)
                .joinedload(Showtime.theater)
                .joinedload(Theater.cinema),
            )
            .where(Booking.id == booking.id)
        )
        .unique()
        .scalar_one()
    )
    return _to_booking_out(loaded)


@router.get("/bookings/my", response_model=list[BookingOut])
def get_my_bookings(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> list[BookingOut]:
    """Lấy toàn bộ danh sách E-Ticket của người dùng đang đăng nhập."""
    rows = (
        db.execute(
            select(Booking)
            .options(
                joinedload(Booking.showtime).joinedload(Showtime.movie),
                joinedload(Booking.showtime)
                .joinedload(Showtime.theater)
                .joinedload(Theater.cinema),
            )
            .where(Booking.user_id == current_user.id)
            .order_by(Booking.created_at.desc(), Booking.id.desc())
        )
        .unique()
        .scalars()
        .all()
    )
    return [_to_booking_out(b) for b in rows]


@router.post("/bookings/{booking_id}/cancel", response_model=BookingOut)
def cancel_booking(
    booking_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> BookingOut:
    """Hủy vé đã đặt và giải phóng lại ghế về sơ đồ phòng chiếu."""
    booking = (
        db.execute(
            select(Booking)
            .options(
                joinedload(Booking.showtime).joinedload(Showtime.movie),
                joinedload(Booking.showtime)
                .joinedload(Showtime.theater)
                .joinedload(Theater.cinema),
            )
            .where(Booking.id == booking_id)
        )
        .unique()
        .scalar_one_or_none()
    )
    if booking is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Không tìm thấy đơn đặt vé.",
        )

    role_name = current_user.role.name if current_user.role else ""
    if booking.user_id != current_user.id and role_name != UserRole.ADMIN.value:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Bạn không có quyền hủy vé của người khác.",
        )

    if booking.status == "cancelled":
        return _to_booking_out(booking)

    booking.status = "cancelled"
    db.commit()
    db.refresh(booking)
    return _to_booking_out(booking)
