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

  /// Surface dark color - for inactive states, progress backgrounds
  static const Color surfaceDark = Color(0xFF2D3748);

  /// Header background color
  static const Color headerBackground = Color(0xFF1E2749);

  /// Progress background light color
  static const Color progressBackgroundLight = Color(0xFFE2E8F0);

  /// Transparent color
  static const Color transparent = Colors.transparent;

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

  /// Tertiary text color - darker gray
  static const Color textTertiary = Color(0xFF9E9E9E);

  /// White color for text on colored backgrounds
  static const Color textWhite = Colors.white;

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

  // ============ Streak/Fire Colors ============
  /// Streak orange - primary fire color
  static const Color streakOrange = Color(0xFFFF6B35);

  /// Streak orange light - secondary fire color
  static const Color streakOrangeLight = Color(0xFFFF8C42);

  /// Streak yellow - fire highlight color
  static const Color streakYellow = Color(0xFFFFD93D);

  /// Streak orange 300 shade for active states
  static final Color streakOrange300 = Colors.orange.shade300;

  // ============ Grey Shades ============
  /// Grey 400 - for secondary text
  static final Color grey400 = Colors.grey.shade400;

  /// Grey 500 - for icons
  static final Color grey500 = Colors.grey.shade500;

  /// Grey 600 - for inactive states
  static final Color grey600 = Colors.grey.shade600;

  // ============ Blue Shades ============
  /// Blue 400 - for gradients
  static final Color blue400 = Colors.blue.shade400;

  /// Blue 600 - for gradients
  static final Color blue600 = Colors.blue.shade600;

  // ============ Rank Colors ============
  /// Gold rank color (1st place)
  static const Color rankGold = Color(0xFFFFD700);

  /// Silver rank color (2nd place)
  static const Color rankSilver = Color(0xFFC0C0C0);

  /// Bronze rank color (3rd place)
  static const Color rankBronze = Color(0xFFCD7F32);

  // ============ Game Colors ============
  /// Laser game background dark
  static const Color laserGameBgDark = Color(0xFF2A0909);

  /// Laser game gun gradient start
  static const Color laserGameGunStart = Color(0xFF2E3B55);

  /// Laser game gun gradient end
  static const Color laserGameGunEnd = Color(0xFF1A1F2E);

  /// Laser game background gradient start
  static const Color laserGameBgStart = Color(0xFF1A1F35);

  /// Laser game background gradient end
  static const Color laserGameBgEnd = Color(0xFF050505);

  // ============ Amber Colors ============
  /// Amber color for XP/rewards
  static const Color amber = Colors.amber;

  // ============ Purple Gradient Colors ============
  /// Purple gradient start
  static final Color gradientPurpleStart = Colors.purple.shade700;

  /// Purple gradient end
  static final Color gradientPurpleEnd = Colors.purple.shade500;

  // ============ Shadow Colors ============
  /// Dark shadow color
  static const Color shadowDark = Colors.black;

  // ============ Cyan Colors ============
  /// Cyan accent for game UI
  static const Color cyanAccent = Colors.cyanAccent;

  // ============ White Overlay Colors ============
  /// White with 10% opacity
  static const Color white10 = Colors.white10;

  /// White with 12% opacity
  static const Color white12 = Colors.white12;

  /// White with 70% opacity
  static final Color white70 = Colors.white.withValues(alpha: 0.7);
}
