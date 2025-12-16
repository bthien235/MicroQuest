import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';

/// Widget hiển thị header HUD của game Laser
class LaserGameHeader extends StatelessWidget {
  final int lives;
  final int score;
  final bool isPaused;
  final bool isGameOver;
  final bool hasPlanes;
  final VoidCallback onBack;
  final VoidCallback onTogglePause;

  const LaserGameHeader({
    super.key,
    required this.lives,
    required this.score,
    required this.isPaused,
    required this.isGameOver,
    required this.hasPlanes,
    required this.onBack,
    required this.onTogglePause,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingMedium,
            vertical: AppDimensions.paddingSmall,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLeftSection(),
              _buildScoreSection(),
              _buildPauseButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeftSection() {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingSmall),
            decoration: BoxDecoration(
              color: AppColors.textWhite.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.textWhite,
              size: AppDimensions.iconMedium,
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.paddingMedium),
        _buildLivesIndicator(),
      ],
    );
  }

  Widget _buildLivesIndicator() {
    return Row(
      children: List.generate(
        3,
        (i) => Padding(
          padding: const EdgeInsets.only(right: AppDimensions.paddingXSmall),
          child: Icon(
            i < lives ? Icons.shield : Icons.shield_outlined,
            color: i < lives ? AppColors.cyanAccent : AppColors.textDisabled,
            size: AppDimensions.iconDefault,
          ),
        ),
      ),
    );
  }

  Widget _buildScoreSection() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.gameBulletWidth,
      ),
      decoration: BoxDecoration(
        color: AppColors.shadowDark.withValues(alpha: 0.6),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(AppDimensions.radiusCircular),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withValues(alpha: 0.2),
            blurRadius: AppDimensions.paddingSmall,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.bolt,
            color: AppColors.warning,
            size: AppDimensions.iconMedium,
          ),
          const SizedBox(width: AppDimensions.paddingXSmall),
          Text(
            '$score',
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.warning,
              fontFamily: 'monospace',
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPauseButton() {
    if (isGameOver || !hasPlanes) {
      return const SizedBox(width: AppDimensions.gameGunBodyHeight);
    }

    return GestureDetector(
      onTap: onTogglePause,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingSmall),
        decoration: BoxDecoration(
          color: AppColors.textWhite.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
        child: Icon(
          isPaused ? Icons.play_arrow : Icons.pause,
          color: AppColors.textWhite,
          size: AppDimensions.iconDefault,
        ),
      ),
    );
  }
}
