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

  // ============ Display Text (Large) ============
  /// Extra large display text (40px, bold) - for scores, big numbers
  static const TextStyle displayLarge = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 40,
    fontWeight: FontWeight.bold,
  );

  /// Large display text (32px, bold) - for streak numbers
  static const TextStyle displayMedium = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );

  /// Medium display text (28px, bold) - for game titles
  static const TextStyle displaySmall = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );

  // ============ Small Text ============
  /// Extra small text (10px) - for tiny labels
  static const TextStyle textXSmall = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 10,
  );

  /// Small text (11px) - for day labels, small captions
  static const TextStyle textSmall = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 11,
  );

  /// Tab label text (13px, bold)
  static const TextStyle tabLabel = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );

  /// Tab label unselected text (13px, normal)
  static const TextStyle tabLabelUnselected = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 13,
    fontWeight: FontWeight.normal,
  );

  // ============ Game Text ============
  /// Game title text (32px, bold, white)
  static const TextStyle gameTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );

  /// Game label text (14px, warning color)
  static const TextStyle gameLabel = TextStyle(
    color: AppColors.warning,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 2,
  );

  /// Game score text (12px, grey)
  static const TextStyle gameScore = TextStyle(
    color: AppColors.textHint,
    fontSize: 12,
  );

  /// Game value text (bold, white)
  static const TextStyle gameValue = TextStyle(
    color: AppColors.textPrimary,
    fontWeight: FontWeight.bold,
  );

  // ============ Dialog Text ============
  /// Dialog title text (24px, bold)
  static const TextStyle dialogTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  /// Dialog body text (14px)
  static const TextStyle dialogBody = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 14,
  );

  // ============ Input Text ============
  /// Input text style (16px)
  static const TextStyle input = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16,
  );

  /// Input label style
  static const TextStyle inputLabel = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 14,
  );

  /// Input hint style
  static const TextStyle inputHint = TextStyle(
    color: AppColors.textHint,
    fontSize: 16,
  );

  // ============ Card Text ============
  /// Card title text (14px, bold, white)
  static const TextStyle cardTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );

  /// Card subtitle text (11px, grey)
  static const TextStyle cardSubtitle = TextStyle(
    color: AppColors.textHint,
    fontSize: 11,
  );

  // ============ Section Text ============
  /// Section title text (20px, bold)
  static const TextStyle sectionTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

  /// Section subtitle text (16px, semi-bold)
  static const TextStyle sectionSubtitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
}
