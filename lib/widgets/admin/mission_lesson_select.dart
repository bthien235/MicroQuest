import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/lesson_model.dart';
import '../../providers/lesson_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';

/// Widget cho phép chọn nhiều lessons trong mission form
class MissionLessonSelect extends StatelessWidget {
  final List<LessonModel> selectedLessons;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final ValueChanged<LessonModel> onToggle;

  const MissionLessonSelect({
    super.key,
    required this.selectedLessons,
    required this.isLoading,
    this.errorMessage,
    required this.onRetry,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final lessonProvider = context.watch<LessonProvider>();
    final allLessons = lessonProvider.lessons;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(),

          // List
          Expanded(
            child: _buildContent(allLessons),
          ),

          // Warning
          if (selectedLessons.isEmpty)
            _buildWarning(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radiusMedium),
          topRight: Radius.circular(AppDimensions.radiusMedium),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu_book, color: AppColors.primary, size: AppDimensions.iconMedium),
          const SizedBox(width: AppDimensions.spaceSmall),
          Text(
            'Chọn bài học *',
            style: AppTextStyles.body1.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          if (selectedLessons.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingSmall, vertical: AppDimensions.paddingXSmall),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${selectedLessons.length}',
                style: AppTextStyles.body3.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(List<LessonModel> allLessons) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              errorMessage!,
              style: AppTextStyles.body2.copyWith(color: AppColors.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.marginSmall),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (allLessons.isEmpty) {
      return Center(
        child: Text(
          'Không có bài học',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      itemCount: allLessons.length,
      itemBuilder: (context, index) {
        final lessonModel = allLessons[index];
        final isSelected = selectedLessons.any((l) => l.id == lessonModel.id);
        return _buildLessonItem(lessonModel, isSelected);
      },
    );
  }

  Widget _buildLessonItem(LessonModel lessonModel, bool isSelected) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: CheckboxListTile(
        dense: true,
        title: Text(
          lessonModel.title,
          style: AppTextStyles.body2.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          '${lessonModel.totalCards} thẻ • ${lessonModel.studyCount} lượt',
          style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary),
        ),
        value: isSelected,
        activeColor: AppColors.primary,
        checkColor: AppColors.textWhite,
        onChanged: (_) => onToggle(lessonModel),
      ),
    );
  }

  Widget _buildWarning() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppDimensions.radiusMedium),
          bottomRight: Radius.circular(AppDimensions.radiusMedium),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: AppColors.error, size: AppDimensions.iconSmall),
          const SizedBox(width: AppDimensions.spaceXSmall),
          Text(
            'Chọn ít nhất 1 bài học',
            style: AppTextStyles.body3.copyWith(color: AppColors.error),
          ),
        ],
      ),
    );
  }
}

