/// Application-wide color palette for CablePro
/// Matching HTML mockup design system
library;

import 'package:flutter/material.dart';

/// Primary brand colors
class AppColors {
  AppColors._();

  // Primary - Indigo Blue (from HTML: #404fb5)
  static const Color primary = Color(0xFF404FB5);
  static const Color primaryLight = Color(0xFF6B7AD4);
  static const Color primaryDark = Color(0xFF2A3580);
  static const Color onPrimary = Colors.white;

  // Secondary - Teal (from HTML: #0d9488 / #009688)
  static const Color secondary = Color(0xFF009688);
  static const Color secondaryLight = Color(0xFF14B8A6);
  static const Color secondaryDark = Color(0xFF00675B);
  static const Color onSecondary = Colors.white;

  // Semantic colors (from HTML mockups)
  static const Color success = Color(0xFF07883F);  // success-green
  static const Color onSuccess = Colors.white;
  static const Color warning = Color(0xFFE73C08);  // warning orange
  static const Color onWarning = Colors.white;
  static const Color error = Color(0xFFE73C08);
  static const Color onError = Colors.white;
  static const Color info = Color(0xFF2196F3);
  static const Color onInfo = Colors.white;

  // Accent colors
  static const Color tealAccent = Color(0xFF14B8A6);
  static const Color orangeAccent = Color(0xFFEA580C);
  static const Color greenAccent = Color(0xFF16A34A);

  // Light theme colors (from HTML: background-light #f6f6f8)
  static const Color backgroundLight = Color(0xFFF6F6F8);
  static const Color surfaceLight = Colors.white;
  static const Color cardLight = Colors.white;
  static const Color dividerLight = Color(0xFFDDDEE3);
  static const Color textPrimaryLight = Color(0xFF121316);
  static const Color textSecondaryLight = Color(0xFF6A6D81);
  static const Color textHintLight = Color(0xFFBDBDBD);

  // Dark theme colors (from HTML: background-dark #14151e)
  static const Color backgroundDark = Color(0xFF14151E);
  static const Color surfaceDark = Color(0xFF1A1C2B);
  static const Color cardDark = Color(0xFF1F2937);  // gray-800
  static const Color dividerDark = Color(0xFF374151); // gray-700
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFF9CA3AF); // gray-400
  static const Color textHintDark = Color(0xFF6B7280); // gray-500

  // Status colors for customers
  static const Color activeStatus = Color(0xFF2E7D32);  // status-green
  static const Color inactiveStatus = Color(0xFF6B7280);
  static const Color overdueStatus = Color(0xFFED6C02);  // status-orange
  static const Color paidStatus = Color(0xFF2E7D32);

  // Payment method colors
  static const Color cashColor = Color(0xFF16A34A);
  static const Color upiColor = Color(0xFF404FB5);
  static const Color cardColor = Color(0xFF6B7280);
  static const Color transferColor = Color(0xFF14B8A6);
  static const Color chequeColor = Color(0xFF795548);

  // FAB color
  static const Color fabTeal = Color(0xFF009688);
}

/// Extension for creating color schemes
extension AppColorScheme on AppColors {
  static ColorScheme lightScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      error: AppColors.error,
      onError: AppColors.onError,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.textPrimaryLight,
    );
  }

  static ColorScheme darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: AppColors.primaryLight,
      onPrimary: AppColors.primaryDark,
      secondary: AppColors.secondaryLight,
      onSecondary: AppColors.secondaryDark,
      error: AppColors.error,
      onError: AppColors.onError,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textPrimaryDark,
    );
  }
}
