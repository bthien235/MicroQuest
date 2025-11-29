import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Application text style constants for consistent typography
/// All text styles used in the app should be defined here
class AppTextStyles {
  // ============ Headings ============
  /// Large heading style (24px, bold)
  static const TextStyle heading1 = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  /// Medium heading style (20px, bold)
  static const TextStyle heading2 = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

  /// Small heading style (18px, bold)
  static const TextStyle heading3 = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  // ============ Body Text ============
  /// Primary body text (16px)
  static const TextStyle body1 = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16,
  );

  /// Secondary body text (14px)
  static const TextStyle body2 = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 14,
  );

  /// Small body text (12px)
  static const TextStyle body3 = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 12,
  );

  // ============ Caption & Labels ============
  /// Caption text (12px, hint color)
  static const TextStyle caption = TextStyle(
    color: AppColors.textHint,
    fontSize: 12,
  );

  /// Label text (14px, medium weight)
  static const TextStyle label = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  // ============ Button Text ============
  /// Button text style (15px, semi-bold)
  static const TextStyle button = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  /// Small button text (14px, semi-bold)
  static const TextStyle buttonSmall = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  // ============ Special Text ============
  /// Error text style
  static const TextStyle error = TextStyle(
    color: AppColors.error,
    fontSize: 14,
  );

  /// Success text style
  static const TextStyle success = TextStyle(
    color: AppColors.success,
    fontSize: 14,
  );

  /// Hint text style for form fields
  static const TextStyle hint = TextStyle(
    color: AppColors.textHint,
    fontSize: 16,
  );
}
