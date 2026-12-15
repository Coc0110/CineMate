# Design System Master File (ui-ux-pro-max)

> **LOGIC:** Khi xây dựng từng màn hình cụ thể, kiểm tra `design-system/cinemate/pages/[page-name].md` trước (ví dụ: `pages/mobile-app.md`). Nếu tồn tại, các quy tắc trong file trang sẽ ghi đè phần tương ứng của `MASTER.md`.

---

**Project:** CineMate — Nền tảng Khám phá Phim, Lịch chiếu, Đánh giá & Trợ lý AI 5 lớp  
**Generated & Refined with:** `ui-ux-pro-max` (`dark-mode-oled` + `AI-Native UI` + `Vibrant & Block-based` + `flutter` / `app-interface` guidelines)  
**Platforms:** Mobile App (Flutter / Android APK) & Admin Web (React)

---

## 1. Color Palette — OLED Dark Cinema & AI-Native Tokens

### Dark Mode (Mặc định cho CineMate Mobile App)

| Role | Hex | Flutter Token | Ý nghĩa sử dụng |
|------|-----|---------------|-----------------|
| Background (OLED) | `#0A0B0E` | `AppTokens.bgOled` | Nền chính tiết kiệm pin OLED, chống mỏi mắt trong rạp |
| Surface | `#12141C` | `AppTokens.surface` | AppBar, Bottom Navigation Bar, Sheet nền |
| Card / Elevated | `#181B26` | `AppTokens.card` | Thẻ phim, cụm rạp, bong bóng chat |
| Card Muted | `#1F2433` | `AppTokens.surfaceAlt` | Input field, filter chip chưa chọn, tag |
| Primary (Cinema Crimson) | `#E11D48` | `AppTokens.primary` | CTA chính, tab đang chọn, trạng thái yêu thích |
| Primary Glow | `#FB7185` | `AppTokens.primarySoft` | Highlight phụ, gradient điểm nhấn |
| AI Violet (Chatbot) | `#7C3AED` | `AppTokens.aiViolet` | Header trợ lý AI, avatar bot, pill AI |
| AI Cyan (Accent) | `#06B6D4` | `AppTokens.aiCyan` | Trạng thái Tool Calling, liên kết phim gợi ý |
| Rating Gold | `#F59E0B` | `AppTokens.gold` | Ngôi sao chấm điểm `avg_rating` |
| Verified / Safe | `#10B981` | `AppTokens.success` | Badge `Live API`, Guardrail Safe, suất chiếu đang mở |
| Destructive / Blocked | `#EF4444` | `AppTokens.danger` | Cảnh báo Spoiler, Guardrail Blocked, lỗi validation |
| Text Primary | `#F8FAFC` | `AppTokens.textPrimary` | Tiêu đề phim, nội dung chính (tương phản > 15:1) |
| Text Secondary | `#94A3B8` | `AppTokens.textSecondary` | Metadata, đạo diễn, thời lượng, giờ chiếu |
| Border / Divider | `#262B3D` | `AppTokens.border` | Viền thẻ `1px`, đường phân cách tinh tế |

### Light Mode (Chế độ sáng tương thích hệ thống)

| Role | Hex | Ý nghĩa sử dụng |
|------|-----|-----------------|
| Background | `#F8FAFC` | Nền sáng sạch sẽ ban ngày |
| Surface / Card | `#FFFFFF` | Thẻ nổi, Bottom Bar |
| Primary | `#E11D48` | Giữ nhận diện thương hiệu CineMate đồng nhất |
| AI Violet | `#6D28D9` | Điểm nhấn Chatbot AI có độ tương phản >= 4.5:1 |
| Text Primary | `#0F172A` | Văn bản chính |
| Text Secondary | `#475569` | Văn bản phụ |
| Border | `#E2E8F0` | Viền thẻ |

---

## 2. Typography & Hierarchy

- **Font Stack:** `Inter` / Hệ thống Sans-serif mặc định trên Android (`Roboto`) & iOS (`SF Pro`) cho độ sắc nét cao với tiếng Việt có dấu.
- **Scale:**
  - `Display / Hero Title`: `24sp`, Weight `700`, Letter-spacing `-0.5`
  - `Section Title`: `18sp`, Weight `700`
  - `Card Title`: `15sp`, Weight `600`, Max 2 dòng (`TextOverflow.ellipsis`)
  - `Body`: `14sp`, Weight `400`, Height `1.45`
  - `Caption / Badge`: `12sp`, Weight `600`

---

## 3. Spacing, Radius & Touch Target Rules (`ui-ux-pro-max` Mobile Guidelines)

| Token | Value | Quy chuẩn bắt buộc |
|-------|-------|---------------------|
| `spaceXs` | `4dp` | Khoảng cách giữa icon và nhãn nhỏ |
| `spaceSm` | `8dp` | Khoảng cách tối thiểu giữa các nút chạm liền kề (`gap >= 8dp`) |
| `spaceMd` | `16dp` | Padding tiêu chuẩn của màn hình và thẻ nội dung |
| `spaceLg` | `24dp` | Khoảng cách giữa các phân mục (Section) |
| `radiusSm` | `8dp` | Badge độ tuổi (`P`, `T13`, `T16`, `T18`), chip trạng thái |
| `radiusMd` | `12dp` | Input field, suất chiếu button, chip bộ lọc |
| `radiusLg` | `16dp` | Movie Card, Cinema Card, Chat Bubble |
| `radiusXl` | `24dp` | Hero Banner, Bottom Sheet |
| `minTouchTarget` | `48dp` | Mọi nút bấm (`IconButton`, ngôi sao vote, chip, tim Watchlist) tối thiểu `48x48dp` trên Android |

---

## 4. Flutter Engineering & UX Checklist (`ui-ux-pro-max` Verified)

- [x] Bọc nội dung màn hình trong `SafeArea` (không để bị che bởi notch hoặc thanh điều hướng cử chỉ).
- [x] Khai báo cả `theme` (Light) và `darkTheme` (OLED Dark) trong `MaterialApp`, truy cập qua `Theme.of(context)`.
- [x] Không dùng emoji thô thay thế cho icon điều hướng — sử dụng bộ `Icons.*` / `Icons.*_rounded` đồng nhất.
- [x] Dùng `ValueKey(item.id)` cho mọi item trong danh sách động (`ListView.builder` / `GridView`).
- [x] Triển khai `dispose()` cho tất cả `TextEditingController`, `ScrollController`, `FocusNode`.
- [x] Cô lập phạm vi rebuild state (`AnimatedBuilder` / `CineMateScope` ở đúng node cần thiết).
- [x] Validation form inline rõ ràng, phản hồi trạng thái loading/error/empty state đầy đủ và có `testWidgets`.

---

## 5. Moveek Booking Funnel (3-Step Conversion) & Seat Color Semantics

| Thành phần | Màu / Token | Ý nghĩa |
|------------|-------------|---------|
| Funnel Progress Bar | `AppTokens.primary` (`#E11D48`) | Bước 1 (Chọn ghế) -> Bước 2 (Thanh toán) -> Bước 3 (Vé QR) |
| Ghế Thường | `AppTokens.surfaceAlt` (`#1F2433`) | Giá cơ sở theo suất chiếu |
| Ghế VIP (Hàng D–F) | Viền `AppTokens.gold` (`#F59E0B`) | Phụ thu vị trí trung tâm rạp (`+15.000đ`) |
| Ghế Đôi / Sweetbox (Hàng H) | Viền/nền hồng `AppTokens.primarySoft` (`#FB7185`) | Ghế đôi lãng mạn hàng cuối (`+30.000đ`) |
| Ghế Đang Chọn | `AppTokens.primary` (`#E11D48`) | Tương tác tức thời, chữ trắng tương phản cao |
| Ghế Đã Đặt | `#334155` + icon khóa | Vô hiệu hóa bấm (`disabled`) |
| % Hài lòng (Moveek Score) | `AppTokens.success` / `AppTokens.gold` | Quy đổi từ `avg_rating` cộng đồng (`(avg_rating/5)*100%`) |
