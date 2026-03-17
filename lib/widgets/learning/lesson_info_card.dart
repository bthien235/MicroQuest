import 'package:flutter/material.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget hiển thị thông tin bộ thẻ
class LessonInfoCard extends StatelessWidget {
  final LessonModel lesson;

  const LessonInfoCard({
    super.key,
    required this.lesson,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight, width: 1),
        ),
        child: Row(
          children: [
            _LessonAvatar(title: lesson.title),
            const SizedBox(width: AppDimensions.paddingSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppDimensions.paddingXSmall),
                  Row(
                    children: [
                      const Icon(
                        Icons.book,
                        color: AppColors.textSecondary,
                        size: AppDimensions.iconSmall,
                      ),
                      const SizedBox(width: AppDimensions.paddingXSmall),
                      Text(
                        '${lesson.totalCards} thuật ngữ',
                        style: AppTextStyles.body3,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget avatar bộ thẻ
class _LessonAvatar extends StatelessWidget {
  final String title;

  const _LessonAvatar({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.iconXLarge,
      height: AppDimensions.iconXLarge,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.error,
            AppColors.error.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Center(
        child: Text(
          title.isNotEmpty ? title.substring(0, 1).toUpperCase() : '?',
          style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
