import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

/// Các hàm định dạng số tiền VNĐ, ngày giờ và bảng màu poster theo từng phim.
class CineFormatters {
  CineFormatters._();

  static String formatVnd(double amount) {
    final value = amount.round().toString();
    final buffer = StringBuffer();
    var count = 0;
    for (var i = value.length - 1; i >= 0; i--) {
      buffer.write(value[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }
    final reversed = buffer.toString().split('').reversed.join();
    return '$reversed đ';
  }

  static String formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String formatDateShort(DateTime dt) {
    final local = dt.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mo = local.month.toString().padLeft(2, '0');
    return '$dd/$mo/${local.year}';
  }

  static List<Color> posterPalette(String slug) {
    switch (slug) {
      case 'dune-part-two':
        return const [Color(0xFFB45309), Color(0xFF451A03), Color(0xFF0A0B0E)];
      case 'mai-2024':
        return const [Color(0xFFE11D48), Color(0xFF881337), Color(0xFF12141C)];
      case 'lat-mat-7':
        return const [Color(0xFF059669), Color(0xFF064E3B), Color(0xFF0A0B0E)];
      case 'kung-fu-panda-4':
        return const [Color(0xFFEA580C), Color(0xFF7C2D12), Color(0xFF12141C)];
      case 'dao-pho-va-piano':
        return const [Color(0xFF4F46E5), Color(0xFF312E81), Color(0xFF0A0B0E)];
      case 'interstellar':
        return const [Color(0xFF0891B2), Color(0xFF1E1B4B), Color(0xFF0A0B0E)];
      default:
        return const [AppTokens.primary, AppTokens.aiViolet, AppTokens.bgOled];
    }
  }

  static Color ageRatingColor(String ageRating) {
    switch (ageRating.toUpperCase()) {
      case 'T18':
        return AppTokens.danger;
      case 'T16':
        return const Color(0xFFF97316);
      case 'T13':
        return AppTokens.gold;
      case 'K':
        return AppTokens.aiCyan;
      default:
        return AppTokens.success;
    }
  }
}
