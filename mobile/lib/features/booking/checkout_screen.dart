import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import 'booking_progress_bar.dart';
import 'ticket_detail_screen.dart';

/// Màn hình Bước 2/3: Áp dụng mã ưu đãi, chọn phương thức thanh toán & xác nhận vé.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.showtime,
    required this.seatMap,
    required this.selectedSeats,
    required this.comboQuantities,
  });

  final ShowtimeModel showtime;
  final SeatMapModel seatMap;
  final List<String> selectedSeats;
  final Map<String, int> comboQuantities;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _voucherController = TextEditingController();
  String? _appliedVoucherCode;
  int _discountPercent = 0;
  String? _voucherError;
  String _paymentMethod = 'momo';
  bool _submitting = false;

  static const _paymentOptions = [
    ('momo', 'Ví MoMo', Icons.account_balance_wallet_rounded, Color(0xFFD82D8B)),
    ('zalopay', 'ZaloPay', Icons.qr_code_scanner_rounded, Color(0xFF0068FF)),
    ('vnpay', 'VNPay QR', Icons.qr_code_2_rounded, AppTokens.aiCyan),
    ('card', 'Thẻ ATM / Visa', Icons.credit_card_rounded, AppTokens.gold),
  ];

  @override
  void dispose() {
    _voucherController.dispose();
    super.dispose();
  }

  double get _ticketSubtotal => widget.selectedSeats
      .fold<double>(0.0, (sum, s) => sum + widget.seatMap.priceForSeat(s));

  double get _comboSubtotal {
    var total = 0.0;
    for (final entry in widget.comboQuantities.entries) {
      final combo =
          widget.seatMap.combos.where((c) => c.id == entry.key).firstOrNull;
      if (combo != null) {
        total += combo.price * entry.value;
      }
    }
    return total;
  }

  double get _subtotal => _ticketSubtotal + _comboSubtotal;

  double get _discountAmount =>
      (_subtotal * _discountPercent / 100.0).roundToDouble();

  double get _finalTotal =>
      (_subtotal - _discountAmount).clamp(0.0, double.infinity);

  void _applyVoucher([String? presetCode]) {
    final code = (presetCode ?? _voucherController.text).trim().toUpperCase();
    if (presetCode != null) {
      _voucherController.text = code;
    }
    if (code.isEmpty) {
      setState(() {
        _appliedVoucherCode = null;
        _discountPercent = 0;
        _voucherError = null;
      });
      return;
    }

    final found = widget.seatMap.vouchers.where((v) => v.code == code);
    if (found.isEmpty) {
      setState(() {
        _appliedVoucherCode = null;
        _discountPercent = 0;
        _voucherError = 'Mã "$code" không hợp lệ. Thử CINEMATE20 hoặc MOVEEK15.';
      });
      return;
    }

    setState(() {
      _appliedVoucherCode = found.first.code;
      _discountPercent = found.first.discountPercent;
      _voucherError = null;
    });
  }

  Future<void> _confirmBooking() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final controller = CineMateScope.of(context);
    final result = await controller.createBooking(
      showtime: widget.showtime,
      seatMap: widget.seatMap,
      seats: widget.selectedSeats,
      comboQuantities: widget.comboQuantities,
      voucherCode: _appliedVoucherCode,
      paymentMethod: _paymentMethod,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (result.error != null || result.booking == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Không thể đặt vé. Vui lòng thử lại.'),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TicketDetailScreen(
          booking: result.booking!,
          justBooked: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán vé')),
      body: SafeArea(
        child: Column(
          children: [
            const BookingProgressBar(currentStep: 2),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                children: [
                  // Tóm tắt suất chiếu
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.showtime.movieTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${widget.showtime.cinemaName} • ${widget.showtime.theaterName}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${CineFormatters.formatTime(widget.showtime.startTime)} • ${CineFormatters.formatDateShort(widget.showtime.startTime)} • ${widget.showtime.languageFormat}',
                            style: const TextStyle(
                              color: AppTokens.aiCyan,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const Divider(height: 20),
                          _SummaryRow(
                            label: 'Ghế (${widget.selectedSeats.join(', ')})',
                            value: CineFormatters.formatVnd(_ticketSubtotal),
                          ),
                          if (_comboSubtotal > 0) ...[
                            const SizedBox(height: 6),
                            _SummaryRow(
                              label: 'Combo Bắp Nước',
                              value: CineFormatters.formatVnd(_comboSubtotal),
                            ),
                          ],
                          if (_discountAmount > 0) ...[
                            const SizedBox(height: 6),
                            _SummaryRow(
                              label:
                                  'Giảm giá ($_appliedVoucherCode -$_discountPercent%)',
                              value:
                                  '-${CineFormatters.formatVnd(_discountAmount)}',
                              valueColor: AppTokens.success,
                            ),
                          ],
                          const Divider(height: 20),
                          _SummaryRow(
                            label: 'Tổng thanh toán',
                            value: CineFormatters.formatVnd(_finalTotal),
                            isBold: true,
                            valueColor: AppTokens.primarySoft,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Voucher giảm giá
                  Text(
                    'Mã giảm giá (Moveek / CineMate Rewards)',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('voucher_input_field'),
                          controller: _voucherController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: 'Nhập mã (ví dụ CINEMATE20)',
                            errorText: _voucherError,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        key: const ValueKey('apply_voucher_btn'),
                        onPressed: () => _applyVoucher(),
                        child: const Text('Áp dụng'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: widget.seatMap.vouchers.map((v) {
                      final selected = _appliedVoucherCode == v.code;
                      return ActionChip(
                        key: ValueKey('voucher_chip_${v.code}'),
                        avatar: Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.local_offer_outlined,
                          size: 16,
                          color: selected ? AppTokens.success : AppTokens.gold,
                        ),
                        label: Text('${v.code} (-${v.discountPercent}%)'),
                        onPressed: () => _applyVoucher(v.code),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Phương thức thanh toán
                  Text(
                    'Phương thức thanh toán',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._paymentOptions.map((opt) {
                    final selected = _paymentMethod == opt.$1;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                        side: BorderSide(
                          color: selected
                              ? AppTokens.primary
                              : theme.colorScheme.outline,
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => setState(() => _paymentMethod = opt.$1),
                        leading: CircleAvatar(
                          backgroundColor: opt.$4.withValues(alpha: 0.16),
                          child: Icon(opt.$3, color: opt.$4),
                        ),
                        title: Text(
                          opt.$2,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: selected ? AppTokens.primary : null,
                        ),
                      ),
                    );
                  }),

                  if (controller.currentUser == null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTokens.aiViolet.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                        border: Border.all(
                          color: AppTokens.aiViolet.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppTokens.aiCyan,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              controller.isBackendOnline
                                  ? 'Bật FastAPI Backend yêu cầu đăng nhập để lưu vé về tài khoản.'
                                  : 'Đang dùng chế độ Demo nội bộ — có thể xuất vé QR ngay lập tức.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Confirm CTA
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: theme.colorScheme.outline),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Tổng tiền', style: theme.textTheme.bodySmall),
                        Text(
                          CineFormatters.formatVnd(_finalTotal),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTokens.primarySoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('confirm_booking_btn'),
                    onPressed: _submitting ? null : _confirmBooking,
                    icon: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline_rounded),
                    label: Text(
                      _submitting ? 'Đang xử lý...' : 'Xác nhận thanh toán',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: isBold
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: (isBold ? theme.textTheme.titleMedium : theme.textTheme.bodyMedium)
              ?.copyWith(
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
