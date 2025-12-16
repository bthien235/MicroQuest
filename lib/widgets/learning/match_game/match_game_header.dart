import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';

/// Header widget hiển thị thời gian, điểm số và nút pause
class MatchGameHeader extends StatelessWidget {
  final ValueNotifier<int> remainingTimeNotifier;
  final ValueNotifier<int> scoreNotifier;
  final ValueNotifier<int> matchedPairsNotifier;
  final VoidCallback onPauseTap;

  const MatchGameHeader({
    super.key,
    required this.remainingTimeNotifier,
    required this.scoreNotifier,
    required this.matchedPairsNotifier,
    required this.onPauseTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  _buildTimerItem(),
                  const SizedBox(width: AppDimensions.paddingSmall),
                  _buildScoreItem(),
                  const SizedBox(width: AppDimensions.paddingSmall),
                  _buildMatchedPairsItem(),
                ],
              ),
            ),
            _buildPauseButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerItem() {
    return ValueListenableBuilder<int>(
      valueListenable: remainingTimeNotifier,
      builder: (context, remainingTime, _) {
        final isLowTime = remainingTime <= 10;
        return _HeaderItem(
          icon: Icons.timer,
          iconColor: isLowTime ? AppColors.error : AppColors.info,
          text: _formatTime(remainingTime),
          textColor: isLowTime ? AppColors.error : AppColors.textPrimary,
          backgroundColor: isLowTime
              ? AppColors.error.withValues(alpha: 0.3)
              : AppColors.cardBackground.withValues(alpha: 0.9),
        );
      },
    );
  }

  Widget _buildScoreItem() {
    return ValueListenableBuilder<int>(
      valueListenable: scoreNotifier,
      builder: (context, score, _) {
        return _HeaderItem(
          icon: Icons.star,
          iconColor: AppColors.warning,
          text: '$score',
          textColor: AppColors.textPrimary,
          backgroundColor: AppColors.cardBackground.withValues(alpha: 0.9),
        );
      },
    );
  }

  Widget _buildMatchedPairsItem() {
    return ValueListenableBuilder<int>(
      valueListenable: matchedPairsNotifier,
      builder: (context, matchedPairs, _) {
        return _HeaderItem(
          icon: Icons.check_circle,
          iconColor: AppColors.success,
          text: '$matchedPairs',
          textColor: AppColors.success,
          backgroundColor: AppColors.cardBackground.withValues(alpha: 0.9),
        );
      },
    );
  }

  Widget _buildPauseButton() {
    return GestureDetector(
      onTap: onPauseTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingSmall),
        decoration: BoxDecoration(
          color: AppColors.cardBackground.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.textSecondary.withValues(alpha: 0.3),
          ),
        ),
        child: const Icon(
          Icons.pause_rounded,
          color: AppColors.textPrimary,
          size: AppDimensions.answerIndicatorSize,
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}

class _HeaderItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;
  final Color backgroundColor;

  const _HeaderItem({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.headerItemPaddingH,
        vertical: AppDimensions.headerItemPaddingV,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: AppDimensions.iconMedium),
          const SizedBox(width: AppDimensions.paddingXSmall),
          Text(
            text,
            style: AppTextStyles.heading3.copyWith(
              color: textColor,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
