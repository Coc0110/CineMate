import 'package:flutter/material.dart';

import '../../core/models/cinemate_models.dart';
import '../../core/state/cinemate_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/widgets/formatters.dart';
import 'booking_progress_bar.dart';
import 'checkout_screen.dart';

/// Màn hình Bước 1/3: Chọn ghế trực quan trên sơ đồ rạp + Combo Bắp Nước.
class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({
    super.key,
    required this.showtime,
  });

  final ShowtimeModel showtime;

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  SeatMapModel? _seatMap;
  bool _loading = true;
  final Set<String> _selectedSeats = <String>{};
  final Map<String, int> _comboQuantities = <String, int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSeats());
  }

  Future<void> _loadSeats() async {
    final controller = CineMateScope.of(context);
    final map = await controller.fetchSeatMap(widget.showtime);
    if (!mounted) return;
    setState(() {
      _seatMap = map;
      _loading = false;
    });
  }

  void _toggleSeat(String seatCode) {
    final map = _seatMap;
    if (map == null) return;
    if (map.bookedSeats.contains(seatCode)) return;
    setState(() {
      if (_selectedSeats.contains(seatCode)) {
        _selectedSeats.remove(seatCode);
      } else {
        if (_selectedSeats.length >= 8) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mỗi đơn chỉ được chọn tối đa 8 ghế.'),
            ),
          );
          return;
        }
        _selectedSeats.add(seatCode);
      }
    });
  }

  void _changeCombo(String comboId, int delta) {
    setState(() {
      final current = _comboQuantities[comboId] ?? 0;
      final next = (current + delta).clamp(0, 10);
      if (next == 0) {
        _comboQuantities.remove(comboId);
      } else {
        _comboQuantities[comboId] = next;
      }
    });
  }

  double get _subtotal {
    final map = _seatMap;
    if (map == null) return 0.0;
    var sum = 0.0;
    for (final s in _selectedSeats) {
      sum += map.priceForSeat(s);
    }
    for (final entry in _comboQuantities.entries) {
      final combo = map.combos.where((c) => c.id == entry.key).firstOrNull;
      if (combo != null) {
        sum += combo.price * entry.value;
      }
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final map = _seatMap;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.showtime.movieTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${widget.showtime.cinemaName} • ${CineFormatters.formatTime(widget.showtime.startTime)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const BookingProgressBar(currentStep: 1),
            Expanded(
              child: _loading || map == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.all(AppTokens.spaceMd),
                      children: [
                        // Màn hình rạp cong OLED
                        _CinemaScreenArc(label: widget.showtime.theaterName),
                        const SizedBox(height: 16),

                        // Sơ đồ ghế
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Column(
                            children: map.rows.map((row) {
                              final isVip = map.vipRows.contains(row);
                              final isCouple = map.coupleRows.contains(row);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 22,
                                      child: Text(
                                        row,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: isCouple
                                              ? AppTokens.primarySoft
                                              : (isVip
                                                  ? AppTokens.gold
                                                  : null),
                                        ),
                                      ),
                                    ),
                                    for (var col = 1; col <= map.cols; col++) ...[
                                      if (col == 6) const SizedBox(width: 14),
                                      _SeatCell(
                                        code: '$row$col',
                                        isBooked:
                                            map.bookedSeats.contains('$row$col'),
                                        isSelected: _selectedSeats
                                            .contains('$row$col'),
                                        isVip: isVip,
                                        isCouple: isCouple,
                                        onTap: () => _toggleSeat('$row$col'),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Chú thích màu ghế
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _SeatLegend(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderColor: theme.colorScheme.outline,
                              label:
                                  'Thường (${CineFormatters.formatVnd(map.basePrice)})',
                            ),
                            _SeatLegend(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderColor: AppTokens.gold,
                              label:
                                  'VIP (+${(map.vipSurcharge / 1000).round()}k)',
                            ),
                            _SeatLegend(
                              color: AppTokens.primarySoft.withValues(alpha: 0.16),
                              borderColor: AppTokens.primarySoft,
                              label:
                                  'Sweetbox (+${(map.coupleSurcharge / 1000).round()}k)',
                            ),
                            const _SeatLegend(
                              color: AppTokens.primary,
                              borderColor: AppTokens.primary,
                              label: 'Đang chọn',
                            ),
                            const _SeatLegend(
                              color: Color(0xFF334155),
                              borderColor: Color(0xFF334155),
                              label: 'Đã đặt',
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Combo Bắp Nước
                        Text(
                          'Thêm Combo Bắp Nước ưu đãi',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...map.combos.map((combo) {
                          final qty = _comboQuantities[combo.id] ?? 0;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppTokens.gold.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.local_drink_rounded,
                                      color: AppTokens.gold,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          combo.name,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          combo.description,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          CineFormatters.formatVnd(combo.price),
                                          style: const TextStyle(
                                            color: AppTokens.primarySoft,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        key: ValueKey('combo_minus_${combo.id}'),
                                        onPressed: qty > 0
                                            ? () => _changeCombo(combo.id, -1)
                                            : null,
                                        icon: const Icon(
                                          Icons.remove_circle_outline_rounded,
                                        ),
                                      ),
                                      Text(
                                        '$qty',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      IconButton(
                                        key: ValueKey('combo_plus_${combo.id}'),
                                        onPressed: () =>
                                            _changeCombo(combo.id, 1),
                                        icon: const Icon(
                                          Icons.add_circle_rounded,
                                          color: AppTokens.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
            ),

            // Bottom summary bar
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
                        Text(
                          _selectedSeats.isEmpty
                              ? 'Chưa chọn ghế'
                              : 'Ghế: ${(_selectedSeats.toList()..sort()).join(', ')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CineFormatters.formatVnd(_subtotal),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTokens.primarySoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    key: const ValueKey('proceed_checkout_btn'),
                    onPressed: _selectedSeats.isEmpty || map == null
                        ? null
                        : () {
                            final orderedSeats = _selectedSeats.toList()..sort();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CheckoutScreen(
                                  showtime: widget.showtime,
                                  seatMap: map,
                                  selectedSeats: orderedSeats,
                                  comboQuantities: Map<String, int>.from(
                                    _comboQuantities,
                                  ),
                                ),
                              ),
                            );
                          },
                    child: const Text('Tiếp tục thanh toán'),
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

class _CinemaScreenArc extends StatelessWidget {
  const _CinemaScreenArc({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        CustomPaint(
          size: const Size(260, 26),
          painter: _ScreenArcPainter(),
        ),
        Text(
          'MÀN HÌNH • $label',
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }
}

class _ScreenArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(8, size.height - 4)
      ..quadraticBezierTo(size.width / 2, -6, size.width - 8, size.height - 4);
    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SeatCell extends StatelessWidget {
  const _SeatCell({
    required this.code,
    required this.isBooked,
    required this.isSelected,
    required this.isVip,
    required this.isCouple,
    required this.onTap,
  });

  final String code;
  final bool isBooked;
  final bool isSelected;
  final bool isVip;
  final bool isCouple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color bg;
    Color border;
    if (isBooked) {
      bg = const Color(0xFF334155);
      border = const Color(0xFF334155);
    } else if (isSelected) {
      bg = AppTokens.primary;
      border = AppTokens.primary;
    } else if (isCouple) {
      bg = AppTokens.primarySoft.withValues(alpha: 0.14);
      border = AppTokens.primarySoft;
    } else if (isVip) {
      bg = theme.colorScheme.surfaceContainerHighest;
      border = AppTokens.gold;
    } else {
      bg = theme.colorScheme.surfaceContainerHighest;
      border = theme.colorScheme.outline;
    }

    return InkWell(
      key: ValueKey('seat_$code'),
      borderRadius: BorderRadius.circular(6),
      onTap: isBooked ? null : onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: border, width: 1.2),
        ),
        child: isBooked
            ? const Icon(Icons.close_rounded, size: 14, color: Colors.white54)
            : Text(
                code,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? Colors.white
                      : theme.textTheme.bodyMedium?.color,
                ),
              ),
      ),
    );
  }
}

class _SeatLegend extends StatelessWidget {
  const _SeatLegend({
    required this.color,
    required this.borderColor,
    required this.label,
  });

  final Color color;
  final Color borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 1.2),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
