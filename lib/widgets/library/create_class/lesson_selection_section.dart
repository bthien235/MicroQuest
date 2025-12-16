import 'package:flutter/material.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/suggested_lesson_model.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/library/create_class/selected_lesson_item.dart';
import 'package:microquest/widgets/library/create_class/new_lesson_item.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Section hiển thị và quản lý danh sách học phần trong lớp
class LessonSelectionSection extends StatelessWidget {
  final List<LessonModel> selectedLessons;
  final List<SuggestedLesson> newLessonsToCreate;
  final String? currentUserId;
  final VoidCallback onAddLesson;
  final VoidCallback onCreateLesson;
  final Function(int) onRemoveSelectedLesson;
  final Function(int) onRemoveNewLesson;

  const LessonSelectionSection({
    super.key,
    required this.selectedLessons,
    required this.newLessonsToCreate,
    required this.currentUserId,
    required this.onAddLesson,
    required this.onCreateLesson,
    required this.onRemoveSelectedLesson,
    required this.onRemoveNewLesson,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: AppDimensions.spaceMedium),
        _buildContent(),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            'Học phần trong lớp',
            style: AppTextStyles.heading3.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                onPressed: onAddLesson,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Chọn'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingSmall,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onCreateLesson,
                icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                label: const Text('Tạo'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.success,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingSmall,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (selectedLessons.isEmpty && newLessonsToCreate.isEmpty) {
      return _buildEmptyState();
    }

    return _buildLessonLists();
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceDialog),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: const EmptyStateView(
        icon: Icons.folder_copy_outlined,
        message: 'Chưa có học phần nào',
        description: 'Thêm học phần để học viên có thể bắt đầu học',
      ),
    );
  }

  Widget _buildLessonLists() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Existing lessons
        if (selectedLessons.isNotEmpty) _buildSelectedLessonsList(),
        // New lessons from AI suggestion
        if (newLessonsToCreate.isNotEmpty) ...[
          if (selectedLessons.isNotEmpty) const SizedBox(height: AppDimensions.spaceDefault),
          _buildNewLessonsHeader(),
          const SizedBox(height: AppDimensions.spaceSmall),
          _buildNewLessonsList(),
        ],
      ],
    );
  }

  Widget _buildSelectedLessonsList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: selectedLessons.length,
      separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMedium),
      itemBuilder: (context, index) {
        final lesson = selectedLessons[index];
        return SelectedLessonItem(
          lesson: lesson,
          isOwner: lesson.creatorId == currentUserId,
          onRemove: () => onRemoveSelectedLesson(index),
        );
      },
    );
  }

  Widget _buildNewLessonsHeader() {
    return Text(
      'Học phần mới từ AI (${newLessonsToCreate.length})',
      style: AppTextStyles.label.copyWith(
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildNewLessonsList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: newLessonsToCreate.length,
      separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.spaceMedium),
      itemBuilder: (context, index) {
        final newLesson = newLessonsToCreate[index];
        return NewLessonItem(
          lesson: newLesson,
          onRemove: () => onRemoveNewLesson(index),
        );
      },
    );
  }
}
