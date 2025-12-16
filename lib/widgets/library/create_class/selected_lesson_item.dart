import 'package:flutter/material.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Widget hiển thị một học phần đã được chọn trong danh sách
class SelectedLessonItem extends StatelessWidget {
  final LessonModel lesson;
  final bool isOwner;
  final VoidCallback onRemove;

  const SelectedLessonItem({
    super.key,
    required this.lesson,
    required this.isOwner,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderTransparent),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppDimensions.paddingMedium),
        leading: _buildLeadingIcon(),
        title: Text(
          lesson.title,
          style: AppTextStyles.body1.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${lesson.totalCards} thẻ • ${isOwner ? "Bạn tạo" : "Được chia sẻ"}',
          style: AppTextStyles.caption,
        ),
        trailing: IconButton(
          icon: const Icon(
            Icons.remove_circle_outline,
            color: AppColors.error,
          ),
          onPressed: onRemove,
        ),
      ),
    );
  }

  Widget _buildLeadingIcon() {
    return Container(
      width: AppDimensions.cardIconContainerSize,
      height: AppDimensions.cardIconContainerSize,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: const Icon(
        Icons.style,
        color: AppColors.primary,
      ),
    );
  }
}
