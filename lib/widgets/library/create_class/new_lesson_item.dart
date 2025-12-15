import 'package:flutter/material.dart';
import 'package:microquest/models/suggested_lesson_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Widget hiển thị một học phần mới từ AI suggestion
class NewLessonItem extends StatelessWidget {
  final SuggestedLesson lesson;
  final VoidCallback onRemove;

  const NewLessonItem({
    super.key,
    required this.lesson,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F3A),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppDimensions.paddingMedium),
        leading: _buildLeadingIcon(),
        title: _buildTitle(),
        subtitle: Text(
          '${lesson.cardCount} thẻ • Sẽ được tạo khi lưu',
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
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: const Icon(
        Icons.auto_awesome,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      children: [
        Expanded(
          child: Text(
            lesson.title,
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            'Mới',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }
}
