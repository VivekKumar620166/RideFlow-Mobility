import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color bgDark = Color(0xFF0A0F1A);
  static const Color surfaceCard = Color(0xFF131B2E);
  static const Color borderSubtle = Color(0xFF24324D);
  static const Color primaryIndigo = Color(0xFF3B82F6);
  static const Color successGreen = Color(0xFF10B981);
  static const Color successGreenBg = Color(0x2410B981);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color dangerRedBg = Color(0x24EF4444);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
}

class AppDimens {
  AppDimens._();

  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double radiusChip = 8;
  static const double radiusCard = 14;
  static const double mapHeight = 200;
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bgDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryIndigo,
          secondary: AppColors.successGreen,
          surface: AppColors.surfaceCard,
          error: AppColors.dangerRed,
        ),
      );
}
