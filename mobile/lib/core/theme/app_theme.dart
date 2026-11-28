import 'package:flutter/material.dart';

/// Giao diện Dark Cinema mặc định cho CineMate Mobile App.
class AppTheme {
  AppTheme._();

  static ThemeData get darkCinemaTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFE50914),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF0F1014),
    );
  }
}
