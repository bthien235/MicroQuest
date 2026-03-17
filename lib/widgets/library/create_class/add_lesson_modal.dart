import 'package:flutter/material.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Modal bottom sheet để chọn học phần thêm vào lớp
class AddLessonModal extends StatelessWidget {
  final List<LessonModel> availableLessons;
  final List<LessonModel> selectedLessons;
  final bool isLoading;
  final Function(LessonModel) onLessonSelected;

  const AddLessonModal({
    super.key,
    required this.availableLessons,
    required this.selectedLessons,
    required this.isLoading,
    required this.onLessonSelected,
  });

  /// Hiển thị modal
  static Future<void> show({
    required BuildContext context,
    required List<LessonModel> availableLessons,
    required List<LessonModel> selectedLessons,
    required bool isLoading,
    required Function(LessonModel) onLessonSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.primaryBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => AddLessonModal(
          availableLessons: availableLessons,
          selectedLessons: selectedLessons,
          isLoading: isLoading,
          onLessonSelected: onLessonSelected,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lessonsToAdd = _getFilteredLessons();

    return Column(
      children: [
        _buildHeader(context),
        Expanded(
          child: _buildContent(context, lessonsToAdd),
        ),
      ],
    );
  }

  List<LessonModel> _getFilteredLessons() {
    return availableLessons
        .where((lesson) => !selectedLessons.any((s) => s.id == lesson.id))
        .toList();
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderTransparent),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Thêm học phần',
            style: AppTextStyles.heading3.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<LessonModel> lessonsToAdd) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (lessonsToAdd.isEmpty) {
      return _buildEmptyState(context);
    }

    return _buildLessonList(context, lessonsToAdd);
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.folder_open,
            color: AppColors.textSecondary,
            size: AppDimensions.iconXLarge,
          ),
          const SizedBox(height: AppDimensions.paddingLarge),
          const Text(
            'Không có học phần nào khả dụng',
            style: AppTextStyles.body2,
          ),
          const SizedBox(height: AppDimensions.spaceSmall),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tạo học phần mới'),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonList(BuildContext context, List<LessonModel> lessons) {
    return ListView.builder(
      itemCount: lessons.length,
      itemBuilder: (context, index) {
        final lesson = lessons[index];
        return _LessonListItem(
          lesson: lesson,
          onAdd: () {
            onLessonSelected(lesson);
          },
        );
      },
    );
  }
}

class _LessonListItem extends StatelessWidget {
  final LessonModel lesson;
  final VoidCallback onAdd;

  const _LessonListItem({
    required this.lesson,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      leading: Container(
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
      ),
      title: Text(
        lesson.title,
        style: AppTextStyles.body1.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        '${lesson.totalCards} thẻ',
        style: AppTextStyles.caption,
      ),
      trailing: IconButton(
        icon: const Icon(
          Icons.add_circle_outline,
          color: AppColors.success,
        ),
        onPressed: onAdd,
      ),
    );
  }
}
