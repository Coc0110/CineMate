"""ORM Model cho giao dịch đặt vé xem phim & combo bắp nước (bookings)."""

from datetime import datetime

from sqlalchemy import DateTime, Float, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.user import utcnow


class Booking(Base):
    """Bảng bookings: lưu đơn đặt vé chọn ghế, combo, voucher và trạng thái E-Ticket."""

    __tablename__ = "bookings"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    booking_code: Mapped[str] = mapped_column(
        String(24), unique=True, nullable=False, index=True
    )
    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True
    )
    showtime_id: Mapped[int] = mapped_column(
        ForeignKey("showtimes.id", ondelete="CASCADE"), nullable=False, index=True
    )
    seats_json: Mapped[str] = mapped_column(Text, nullable=False, default="[]")
    combos_json: Mapped[str] = mapped_column(Text, nullable=False, default="[]")
    voucher_code: Mapped[str | None] = mapped_column(String(32), nullable=True)
    discount_amount: Mapped[float] = mapped_column(Float, nullable=False, default=0.0)
    total_amount: Mapped[float] = mapped_column(Float, nullable=False)
    payment_method: Mapped[str] = mapped_column(
        String(32), nullable=False, default="momo"
    )
    status: Mapped[str] = mapped_column(
        String(20), nullable=False, default="confirmed"
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, default=utcnow
    )

    user: Mapped["User"] = relationship()
    showtime: Mapped["Showtime"] = relationship()
