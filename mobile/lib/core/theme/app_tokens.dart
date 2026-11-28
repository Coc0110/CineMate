import 'package:flutter/material.dart';

/// Design Tokens chuẩn hóa từ skill `ui-ux-pro-max`
/// (`dark-mode-oled` + `AI-Native UI` + `app-interface` mobile guidelines).
class AppTokens {
  AppTokens._();

  // OLED Dark Cinema Surfaces
  static const Color bgOled = Color(0xFF0A0B0E);
  static const Color surface = Color(0xFF12141C);
  static const Color card = Color(0xFF181B26);
  static const Color surfaceAlt = Color(0xFF1F2433);
  static const Color borderDark = Color(0xFF262B3D);

  // Light Cinema Surfaces
  static const Color bgLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceAltLight = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Brand & AI Accents
  static const Color primary = Color(0xFFE11D48);
  static const Color primarySoft = Color(0xFFFB7185);
  static const Color aiViolet = Color(0xFF7C3AED);
  static const Color aiCyan = Color(0xFF06B6D4);
  static const Color gold = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color danger = Color(0xFFEF4444);

  // Typography Colors
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);

  // Spacing Scale
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 32.0;

  // Radius Scale
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;

  // Mobile Touch Target Standard (Android 48dp / iOS 44pt)
  static const double minTouchTarget = 48.0;
}
