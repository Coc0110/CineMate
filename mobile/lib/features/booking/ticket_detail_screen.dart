import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import 'booking_progress_bar.dart';

/// Màn hình Bước 3/3: E-Ticket QR điện tử chuẩn rạp chiếu phim & nút hủy vé.
class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({
    super.key,
    required this.booking,
    this.justBooked = false,
  });

  final BookingModel booking;
  final bool justBooked;

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  bool _cancelling = false;

  Future<void> _confirmCancel(BookingModel current) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hủy vé đã đặt?'),
        content: Text(
          'Vé ${current.bookingCode} (Ghế ${current.seats.join(', ')}) sẽ được hủy và giải phóng ghế về sơ đồ phòng chiếu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Giữ lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppTokens.danger),
            child: const Text('Xác nhận hủy'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _cancelling = true);
    final err = await CineMateScope.of(context).cancelBooking(current.id);
    if (!mounted) return;
    setState(() => _cancelling = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err ?? 'Đã hủy vé ${current.bookingCode} và hoàn trả ghế.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final current = controller.myBookings
            .where((b) => b.id == widget.booking.id)
            .firstOrNull ??
        widget.booking;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Vé điện tử E-Ticket')),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.justBooked) const BookingProgressBar(currentStep: 3),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTokens.spaceMd),
                children: [
                  if (widget.justBooked)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTokens.success.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                        border: Border.all(
                          color: AppTokens.success.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            color: AppTokens.success,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Đặt vé thành công! Đưa mã QR này tại cổng soát vé rạp để vào phòng chiếu.',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Thẻ vé rạp phong cách đục lỗ
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: AppTokens.surfaceAlt,
                            border: Border(
                              top: BorderSide(
                                color: AppTokens.primary,
                                width: 3.5,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'CINEMATE E-TICKET',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: current.isConfirmed
                                          ? AppTokens.success
                                          : AppTokens.danger,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      current.isConfirmed
                                          ? 'ĐÃ XÁC NHẬN'
                                          : 'ĐÃ HỦY',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                current.movieTitle,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                current.languageFormat,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // QR Zone
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Column(
                            children: [
                              BookingQrCode(bookingCode: current.bookingCode),
                              const SizedBox(height: 10),
                              Text(
                                current.bookingCode,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2.0,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Đường đục lỗ ngăn cách vé
                        Row(
                          children: [
                            Container(
                              width: 14,
                              height: 28,
                              decoration: BoxDecoration(
                                color: theme.scaffoldBackgroundColor,
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(14),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: theme.colorScheme.outline,
                                thickness: 1,
                              ),
                            ),
                            Container(
                              width: 14,
                              height: 28,
                              decoration: BoxDecoration(
                                color: theme.scaffoldBackgroundColor,
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(14),
                                ),
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _TicketInfoRow(
                                label: 'Rạp chiếu',
                                value: current.cinemaName,
                              ),
                              _TicketInfoRow(
                                label: 'Phòng chiếu',
                                value: current.theaterName,
                              ),
                              _TicketInfoRow(
                                label: 'Suất chiếu',
                                value:
                                    '${CineFormatters.formatTime(current.startTime)} • ${CineFormatters.formatDateShort(current.startTime)}',
                              ),
                              _TicketInfoRow(
                                label: 'Ghế đã đặt',
                                value: current.seats.join(', '),
                                highlight: true,
                              ),
                              if (current.combos.isNotEmpty)
                                _TicketInfoRow(
                                  label: 'Combo Bắp Nước',
                                  value: current.combos
                                      .map((c) => '${c.qty}x ${c.name}')
                                      .join('\n'),
                                ),
                              if (current.voucherCode != null)
                                _TicketInfoRow(
                                  label: 'Voucher',
                                  value:
                                      '${current.voucherCode} (-${CineFormatters.formatVnd(current.discountAmount)})',
                                ),
                              _TicketInfoRow(
                                label: 'Thanh toán',
                                value:
                                    '${current.paymentMethod.toUpperCase()} • ${CineFormatters.formatVnd(current.totalAmount)}',
                                highlight: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (current.isConfirmed)
                    OutlinedButton.icon(
                      key: const ValueKey('cancel_booking_btn'),
                      onPressed:
                          _cancelling ? null : () => _confirmCancel(current),
                      icon: const Icon(
                        Icons.cancel_outlined,
                        color: AppTokens.danger,
                      ),
                      label: Text(
                        _cancelling ? 'Đang hủy...' : 'Hủy vé & hoàn ghế',
                        style: const TextStyle(color: AppTokens.danger),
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

class _TicketInfoRow extends StatelessWidget {
  const _TicketInfoRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                color: highlight ? AppTokens.primarySoft : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
