import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget thanh tiến độ cho flashcard learning
class FlashcardProgressBar extends StatelessWidget {
  final int masteredCount;
  final int totalCount;
  final int progressPercent;

  const FlashcardProgressBar({
    super.key,
    required this.masteredCount,
    required this.totalCount,
    required this.progressPercent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceLarge,
        vertical: AppDimensions.spaceXSmall,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$masteredCount / $totalCount',
                style: AppTextStyles.caption,
              ),
              Text(
                '$progressPercent%',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingXSmall),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            child: LinearProgressIndicator(
              value: masteredCount / totalCount,
              backgroundColor: AppColors.cardBackground,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.success),
              minHeight: AppDimensions.progressBarHeight,
            ),
          ),
        ],
      ),
    );
  }
}
