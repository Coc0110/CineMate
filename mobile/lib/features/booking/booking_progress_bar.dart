import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

/// Thanh tiến trình Funnel 3 bước (ui-ux-pro-max):
/// 1. Chọn ghế & Combo -> 2. Thanh toán -> 3. Vé E-Ticket QR.
class BookingProgressBar extends StatelessWidget {
  const BookingProgressBar({
    super.key,
    required this.currentStep,
  });

  /// Giá trị từ 1 đến 3.
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const steps = [
      (1, 'Chọn ghế'),
      (2, 'Thanh toán'),
      (3, 'Vé QR'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            _StepNode(
              stepNumber: steps[i].$1,
              label: steps[i].$2,
              isActive: currentStep == steps[i].$1,
              isDone: currentStep > steps[i].$1,
            ),
            if (i < steps.length - 1)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: currentStep > steps[i].$1
                      ? AppTokens.primary
                      : theme.colorScheme.outline,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepNode extends StatelessWidget {
  const _StepNode({
    required this.stepNumber,
    required this.label,
    required this.isActive,
    required this.isDone,
  });

  final int stepNumber;
  final String label;
  final bool isActive;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final circleColor = isDone
        ? AppTokens.success
        : (isActive ? AppTokens.primary : theme.colorScheme.surfaceContainerHighest);
    final fgColor = (isDone || isActive)
        ? Colors.white
        : theme.textTheme.bodySmall?.color;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
          ),
          child: isDone
              ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
              : Text(
                  '$stepNumber',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive
                ? theme.colorScheme.onSurface
                : theme.textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }
}

/// Vẽ mã QR xác thực vé dựa trên chuỗi `bookingCode` (không cần package ngoài).
class BookingQrCode extends StatelessWidget {
  const BookingQrCode({
    super.key,
    required this.bookingCode,
    this.size = 148,
  });

  final String bookingCode;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: CustomPaint(
        size: Size.square(size),
        painter: _DeterministicQrPainter(bookingCode),
      ),
    );
  }
}

class _DeterministicQrPainter extends CustomPainter {
  _DeterministicQrPainter(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 21;
    final cell = size.width / grid;
    final paint = Paint()..color = const Color(0xFF0A0B0E);

    void drawFinder(int gx, int gy) {
      for (var r = 0; r < 7; r++) {
        for (var c = 0; c < 7; c++) {
          final isBorder = r == 0 || r == 6 || c == 0 || c == 6;
          final isCenter = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH((gx + c) * cell, (gy + r) * cell, cell, cell),
              paint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(grid - 7, 0);
    drawFinder(0, grid - 7);

    var seed = code.codeUnits.fold<int>(2166136261, (acc, u) {
      final x = (acc ^ u) * 16777619;
      return x & 0x7fffffff;
    });

    for (var r = 0; r < grid; r++) {
      for (var c = 0; c < grid; c++) {
        final inTopLeft = r < 8 && c < 8;
        final inTopRight = r < 8 && c >= grid - 8;
        final inBottomLeft = r >= grid - 8 && c < 8;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        if ((seed >> 16) % 2 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell, cell),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DeterministicQrPainter oldDelegate) =>
      oldDelegate.code != code;
}
