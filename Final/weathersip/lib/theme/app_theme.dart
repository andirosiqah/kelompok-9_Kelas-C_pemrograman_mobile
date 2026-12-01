
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF287F9B);
  static const Color secondary = Color(0xFFD8F1EC);
  static const Color background = Color(0xFFEAF8FC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF244653);
  static const Color grey = Color(0xFF8A9AA7);

  static const Color sunshine = Color(0xFFFFF0BE);
  static const Color accentBlue = Color(0xFF2AA8D6);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.white,
      ),

      scaffoldBackgroundColor: AppColors.background,

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        centerTitle: false,
      ),

      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: const EdgeInsets.symmetric(
          horizontal: 0, 
          vertical: 8,
          ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.06),
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          color: AppColors.darkText,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          color: AppColors.darkText,
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          color: AppColors.darkText,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
        fontSize: 18,
        color: AppColors.darkText,
        fontWeight: FontWeight.w600,
        ),
      titleMedium: TextStyle(
        fontSize: 16,
        color: AppColors.darkText,
        fontWeight: FontWeight.w600,
        ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: AppColors.darkText,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: AppColors.grey,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        color: AppColors.grey,
      ),
    ),
    );
  }
}
