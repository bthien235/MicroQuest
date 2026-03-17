import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget thanh tiến trình trong chế độ quiz
class QuizProgressBar extends StatelessWidget {
  final int currentIndex;
  final int totalCount;
  final int correctCount;

  const QuizProgressBar({
    super.key,
    required this.currentIndex,
    required this.totalCount,
    required this.correctCount,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentIndex + 1) / totalCount;
    final progressPercent = (progress * 100).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Thông tin tiến trình
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Số câu hiện tại / tổng
            Row(
              children: [
                const Icon(
                  Icons.quiz_outlined,
                  color: AppColors.textSecondary,
                  size: AppDimensions.iconSmall,
                ),
                const SizedBox(width: AppDimensions.paddingXSmall),
                Text(
                  'Câu ${currentIndex + 1}/$totalCount',
                  style: AppTextStyles.body3.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            
            // Số câu đúng
            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                  size: AppDimensions.iconSmall,
                ),
                const SizedBox(width: AppDimensions.paddingXSmall),
                Text(
                  'Đúng: $correctCount',
                  style: AppTextStyles.body3.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            
            // Phần trăm
            Text(
              '$progressPercent%',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: AppDimensions.paddingSmall),
        
        // Thanh tiến trình
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.borderLight,
            valueColor: AlwaysStoppedAnimation<Color>(
              correctCount > currentIndex / 2
                  ? AppColors.success
                  : AppColors.primary,
            ),
            minHeight: AppDimensions.progressBarHeightMedium,
          ),
        ),
      ],
    );
  }
}
