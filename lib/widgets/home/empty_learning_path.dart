import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget hiển thị empty state khi chưa có class được chọn
class EmptyLearningPath extends StatelessWidget {
  final VoidCallback onPickLesson;

  const EmptyLearningPath({
    super.key,
    required this.onPickLesson,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight, width: 1),
        ),
        child: Column(
          children: [
            Icon(
              Icons.school_outlined,
              color: Colors.grey.shade500,
              size: AppDimensions.iconXLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              'Lộ trình học',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 8),
            Text(
              'Chọn một bài học từ lớp để xem lộ trình học tập',
              style: AppTextStyles.body2.copyWith(
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onPickLesson,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Chọn bài học'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
