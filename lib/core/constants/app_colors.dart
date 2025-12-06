import 'package:flutter/material.dart';

/// Application color constants for consistent theming
/// All colors used in the app should be defined here
class AppColors {
  // ============ Background Colors ============
  /// Primary background color - dark blue
  static const Color primaryBackground = Color(0xFF0A1628);

  /// Secondary background color - lighter dark blue
  static const Color secondaryBackground = Color(0xFF1A1F3A);

  /// Card background color
  static const Color cardBackground = Color(0xFF1A2C42);

  /// Dark background for inputs
  static const Color inputBackground = Color(0xFF0A0E27);

  // ============ Primary Colors ============
  /// Primary brand color - blue
  static const Color primary = Colors.blue;

  /// Light variant of primary color
  static const Color primaryLight = Color(0xFF64B5F6);

  /// Dark variant of primary color
  static const Color primaryDark = Color(0xFF1976D2);

  // ============ Text Colors ============
  /// Primary text color - white
  static const Color textPrimary = Colors.white;

  /// Secondary text color - light gray
  static const Color textSecondary = Color(0xFFB0BEC5);

  /// Hint text color - gray
  static const Color textHint = Color(0xFF78909C);

  /// Disabled text color
  static const Color textDisabled = Colors.grey;

  // ============ Status Colors ============
  /// Success color - green
  static const Color success = Colors.green;

  /// Error color - red
  static const Color error = Colors.red;

  /// Warning color - orange
  static const Color warning = Colors.orange;

  /// Info color - blue
  static const Color info = Colors.blue;

  // ============ Border Colors ============
  /// Light border color
  static const Color borderLight = Color(0xFF37474F);

  /// Dark border color
  static const Color borderDark = Color(0xFF263238);

  /// Transparent border
  static const Color borderTransparent = Colors.white10;

  // ============ Overlay Colors ============
  /// Semi-transparent black overlay
  static const Color overlayDark = Colors.black87;

  /// Semi-transparent white overlay
  static const Color overlayLight = Colors.white10;

  // ============ Gradient Colors ============
  /// Blue gradient start
  static final Color gradientBlueStart = Colors.blue.shade700;

  /// Blue gradient end
  static final Color gradientBlueEnd = Colors.blue.shade500;

  // ============ Rank Colors ============
  /// Gold rank color (1st place)
  static const Color rankGold = Color(0xFFFFD700);

  /// Silver rank color (2nd place)
  static const Color rankSilver = Color(0xFFC0C0C0);

  /// Bronze rank color (3rd place)
  static const Color rankBronze = Color(0xFFCD7F32);
}
