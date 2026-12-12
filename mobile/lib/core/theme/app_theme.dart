import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Giao diện Cinema Tối (mặc định kiểu Netflix / CGV / Moveek Dark) và Sáng cho CineMate.
class AppTheme {
  AppTheme._();

  static ThemeData get darkCinemaTheme {
    const colorScheme = ColorScheme.dark(
      primary: AppTokens.primary,
      onPrimary: Colors.white,
      secondary: AppTokens.surfaceAlt,
      onSecondary: AppTokens.textPrimaryDark,
      tertiary: AppTokens.gold,
      surface: AppTokens.surface,
      onSurface: AppTokens.textPrimaryDark,
      surfaceContainerHighest: AppTokens.surfaceAlt,
      error: AppTokens.danger,
      onError: Colors.white,
      outline: AppTokens.borderDark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppTokens.bgOled,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppTokens.bgOled,
        foregroundColor: AppTokens.textPrimaryDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppTokens.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          side: const BorderSide(color: AppTokens.borderDark, width: 0.8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 62,
        backgroundColor: AppTokens.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected
                ? AppTokens.primary
                : AppTokens.textSecondaryDark,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppTokens.textPrimaryDark
                : AppTokens.textSecondaryDark,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surfaceAlt,
        hintStyle: const TextStyle(
          color: AppTokens.textSecondaryDark,
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: const BorderSide(color: AppTokens.borderDark, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: const BorderSide(color: AppTokens.primary, width: 1.4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppTokens.surfaceAlt,
        selectedColor: AppTokens.primary,
        side: const BorderSide(color: AppTokens.borderDark, width: 0.8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        labelStyle: const TextStyle(
          color: AppTokens.textPrimaryDark,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppTokens.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(AppTokens.minTouchTarget, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.textPrimaryDark,
          minimumSize: const Size(AppTokens.minTouchTarget, 46),
          side: const BorderSide(color: AppTokens.borderDark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppTokens.borderDark,
        thickness: 0.8,
      ),
    );
  }

  static ThemeData get lightCinemaTheme {
    const colorScheme = ColorScheme.light(
      primary: AppTokens.primary,
      onPrimary: Colors.white,
      secondary: AppTokens.surfaceAltLight,
      onSecondary: AppTokens.textPrimaryLight,
      tertiary: AppTokens.gold,
      surface: AppTokens.surfaceLight,
      onSurface: AppTokens.textPrimaryLight,
      surfaceContainerHighest: AppTokens.surfaceAltLight,
      error: AppTokens.danger,
      onError: Colors.white,
      outline: AppTokens.borderLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppTokens.bgLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppTokens.surfaceLight,
        foregroundColor: AppTokens.textPrimaryLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppTokens.surfaceLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          side: const BorderSide(color: AppTokens.borderLight, width: 0.8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 62,
        backgroundColor: AppTokens.surfaceLight,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected
                ? AppTokens.primary
                : AppTokens.textSecondaryLight,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppTokens.textPrimaryLight
                : AppTokens.textSecondaryLight,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surfaceAltLight,
        hintStyle: const TextStyle(color: AppTokens.textSecondaryLight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: const BorderSide(color: AppTokens.borderLight, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: const BorderSide(color: AppTokens.primary, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppTokens.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(AppTokens.minTouchTarget, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.textPrimaryLight,
          minimumSize: const Size(AppTokens.minTouchTarget, 46),
          side: const BorderSide(color: AppTokens.borderLight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppTokens.borderLight,
        thickness: 0.8,
      ),
    );
  }
}
