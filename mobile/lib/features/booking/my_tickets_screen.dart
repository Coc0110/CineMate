import 'package:flutter/material.dart';

import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import 'ticket_detail_screen.dart';

/// Màn hình danh sách Vé của tôi (E-Ticket QR): lọc Vé hiện tại / Đã hủy.
class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  bool _showCancelled = false;

  @override
  Widget build(BuildContext context) {
    final controller = CineMateScope.of(context);
    final theme = Theme.of(context);
    final items = controller.myBookings
        .where((b) => _showCancelled ? !b.isConfirmed : b.isConfirmed)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Vé của tôi (E-Ticket)')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(
                      'Vé hiện tại (${controller.confirmedBookingsCount})',
                    ),
                    selected: !_showCancelled,
                    onSelected: (_) => setState(() => _showCancelled = false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Đã hủy'),
                    selected: _showCancelled,
                    onSelected: (_) => setState(() => _showCancelled = true),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _showCancelled
                              ? 'Bạn chưa có vé nào bị hủy.'
                              : 'Chưa có vé đặt chỗ nào. Chọn một suất chiếu ở tab Lịch chiếu để đặt ghế ngay!',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppTokens.spaceMd),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final booking = items[index];
                        return Card(
                          key: ValueKey('ticket_card_${booking.bookingCode}'),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusLg),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      TicketDetailScreen(booking: booking),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: (booking.isConfirmed
                                              ? AppTokens.primary
                                              : AppTokens.danger)
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.qr_code_2_rounded,
                                      size: 28,
                                      color: booking.isConfirmed
                                          ? AppTokens.primarySoft
                                          : AppTokens.danger,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                booking.movieTitle,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              booking.bookingCode,
                                              style: const TextStyle(
                                                color: AppTokens.aiCyan,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${booking.cinemaName} • Ghế ${booking.seats.join(', ')}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${CineFormatters.formatTime(booking.startTime)} (${CineFormatters.formatDateShort(booking.startTime)}) • ${CineFormatters.formatVnd(booking.totalAmount)}',
                                          style: const TextStyle(
                                            color: AppTokens.gold,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
