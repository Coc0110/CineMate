"""Pydantic v2 Schemas cho Sơ đồ ghế, Combo bắp nước, Voucher và Đặt vé E-Ticket."""

from datetime import datetime

from pydantic import BaseModel, Field


class ComboItemOut(BaseModel):
    """Thông tin một combo bắp nước tại quầy rạp."""

    id: str
    name: str
    description: str
    price: float


class ComboOrderIn(BaseModel):
    """Số lượng combo khách hàng chọn kèm theo vé."""

    id: str = Field(min_length=1, max_length=40)
    qty: int = Field(ge=1, le=20)


class BookedComboOut(BaseModel):
    """Combo đã lưu trong đơn đặt vé."""

    id: str
    name: str
    qty: int
    price: float


class VoucherInfoOut(BaseModel):
    """Thông tin mã ưu đãi hợp lệ."""

    code: str
    discount_percent: int
    description: str


class SeatMapOut(BaseModel):
    """Sơ đồ ghế phòng chiếu, danh sách ghế đã đặt, combos và voucher khả dụng."""

    showtime_id: int
    movie_title: str
    cinema_name: str
    theater_name: str
    start_time: datetime
    base_price: float
    vip_surcharge: float
    couple_surcharge: float
    rows: list[str]
    cols: int
    vip_rows: list[str]
    couple_rows: list[str]
    booked_seats: list[str]
    combos: list[ComboItemOut]
    vouchers: list[VoucherInfoOut]


class BookingCreateIn(BaseModel):
    """Dữ liệu tạo đơn đặt vé mới."""

    showtime_id: int = Field(ge=1)
    seats: list[str] = Field(min_length=1, max_length=12)
    combos: list[ComboOrderIn] = Field(default_factory=list)
    voucher_code: str | None = Field(default=None, max_length=32)
    payment_method: str = Field(default="momo", min_length=2, max_length=32)


class BookingOut(BaseModel):
    """Thông tin đầy đủ của một E-Ticket đã đặt."""

    id: int
    booking_code: str
    showtime_id: int
    movie_id: int
    movie_title: str
    movie_poster_url: str | None = None
    cinema_name: str
    theater_name: str
    start_time: datetime
    language_format: str
    seats: list[str]
    combos: list[BookedComboOut]
    voucher_code: str | None = None
    discount_amount: float
    total_amount: float
    payment_method: str
    status: str
    created_at: datetime
