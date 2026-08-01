import 'package:flutter/material.dart';

import 'colors.dart';
import 'typography.dart';

/// Centralized [ThemeData] for the whole application.
abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryRed,
        primary: AppColors.primaryRed,
        secondary: AppColors.yellow,
        surface: AppColors.white,
        onSurface: AppColors.black,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: AppTypography.heading,
        headlineSmall: AppTypography.subheading,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
      ),
      dividerTheme: DividerThemeData(color: AppColors.black),
    );
  }

  static ThemeData get dark {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryRed,
        primary: AppColors.primaryRed,
        secondary: AppColors.yellow,
        surface: AppColors.white,
        onSurface: AppColors.black,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: AppTypography.heading,
        headlineSmall: AppTypography.subheading,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
      ),
      dividerTheme: DividerThemeData(color: AppColors.black),
    );
  }
}
