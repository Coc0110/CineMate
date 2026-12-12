import 'package:flutter/material.dart';

/// Design Tokens phong cách Cinema Tối thương mại (Netflix / CGV / Moveek Dark):
/// Tiết chế 1 màu nhấn Đỏ Điện Ảnh (#E50914) trên nền Đen than (#0B0B0D) trung tính.
class AppTokens {
  AppTokens._();

  // Cinema Dark Neutral Surfaces (không ám xanh/tím)
  static const Color bgOled = Color(0xFF0B0B0D);
  static const Color surface = Color(0xFF141417);
  static const Color card = Color(0xFF1B1B1F);
  static const Color surfaceAlt = Color(0xFF232329);
  static const Color borderDark = Color(0xFF26262B);

  // Light Cinema Surfaces
  static const Color bgLight = Color(0xFFF6F6F8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceAltLight = Color(0xFFECEEF2);
  static const Color borderLight = Color(0xFFDCDCE2);

  // Brand & Semantic Accents (tiết chế theo ngôn ngữ sản phẩm thật)
  static const Color primary = Color(0xFFE50914);
  static const Color primarySoft = Color(0xFFFF3B45);
  static const Color aiViolet = Color(0xFF2E2E36);
  static const Color aiCyan = Color(0xFFD4D4D8);
  static const Color gold = Color(0xFFF5B731);
  static const Color success = Color(0xFF22C55E);
  static const Color danger = Color(0xFFEF4444);

  // Typography Colors
  static const Color textPrimaryDark = Color(0xFFF5F5F7);
  static const Color textSecondaryDark = Color(0xFF8E8E93);
  static const Color textPrimaryLight = Color(0xFF111114);
  static const Color textSecondaryLight = Color(0xFF5A5A62);

  // Spacing Scale
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 32.0;

  // Radius Scale
  static const double radiusSm = 8.0;
  static const double radiusMd = 10.0;
  static const double radiusLg = 14.0;
  static const double radiusXl = 20.0;

  // Mobile Touch Target Standard (Android 48dp / iOS 44pt)
  static const double minTouchTarget = 48.0;
}
