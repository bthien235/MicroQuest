import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/enums/library_filter.dart';
import 'package:microquest/models/enums/library_content_filter.dart';
import 'package:microquest/widgets/cards/study_set_card.dart';
import 'package:microquest/widgets/cards/class_card.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/routes/navigation_service.dart';

/// Content widget for Library screen
class LibraryContent extends StatelessWidget {
  final List<LessonModel> lessons;
  final List<ClassModel> classes;
  final LibraryFilter selectedFilter;
  final Set<LibraryContentFilter> selectedContentFilters;
  final VoidCallback onRefresh;
  final VoidCallback onShowJoinDialog;

  const LibraryContent({
    super.key,
    required this.lessons,
    required this.classes,
    required this.selectedFilter,
    required this.selectedContentFilters,
    required this.onRefresh,
    required this.onShowJoinDialog,
  });

  /// Check if study sets should be shown based on content filters
  bool get _showStudySets {
    // If no content filter selected, show all
    if (selectedContentFilters.isEmpty) return true;
    return selectedContentFilters.contains(LibraryContentFilter.studySets);
  }

  /// Check if classes should be shown based on content filters
  bool get _showClasses {
    // If no content filter selected, show all
    if (selectedContentFilters.isEmpty) return true;
    return selectedContentFilters.contains(LibraryContentFilter.classes);
  }

  @override
  Widget build(BuildContext context) {
    final filteredLessons = _showStudySets ? lessons : <LessonModel>[];
    final filteredClasses = _showClasses ? classes : <ClassModel>[];

    if (filteredLessons.isEmpty && filteredClasses.isEmpty) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Study sets section
          if (filteredLessons.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMedium,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _getLessonSectionTitle(),
                    style: AppTextStyles.heading3,
                  ),
                  Text(
                    '${filteredLessons.length} bộ thẻ',
                    style: AppTextStyles.body2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSmall),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
              ),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppDimensions.spaceSmall,
                mainAxisSpacing: AppDimensions.spaceSmall,
                childAspectRatio: 0.9,
                children: filteredLessons.map((lesson) {
                  return StudySetCard(
                    icon: Icons.style,
                    title: lesson.title,
                    description: lesson.description.isNotEmpty 
                        ? lesson.description 
                        : null,
                    subtitle: '${lesson.totalCards} thẻ',
                    progress: 0.0,
                    cardCount: lesson.totalCards,
                    studyCount: lesson.studyCount,
                    onTap: () async {
                      final result = await NavigationService.toLearningModes(lesson);
                      // Refresh if lesson was deleted
                      if (result == true) {
                        onRefresh();
                      }
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLarge),
          ],

          // Classes section
          if (filteredClasses.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _getClassSectionTitle(),
                    style: AppTextStyles.heading3,
                  ),
                  Text(
                    '${filteredClasses.length} lớp học',
                    style: AppTextStyles.body2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSmall),
            Column(
              children: filteredClasses.map((classModel) {
                return ClassCard(
                  classModel: classModel,
                  onTap: () async {
                    final result = await NavigationService.toClassDetails(classModel);
                    // Refresh if class was modified (deleted/left)
                    if (result == true) {
                      onRefresh();
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppDimensions.spaceLarge),
          ],
        ],
      ),
    );
  }

  String _getLessonSectionTitle() {
    switch (selectedFilter) {
      case LibraryFilter.mine:
        return 'Bộ thẻ của tôi';
      case LibraryFilter.saved:
        return 'Bộ thẻ đã lưu';
      case LibraryFilter.all:
        return 'Tất cả bộ thẻ';
    }
  }

  String _getClassSectionTitle() {
    switch (selectedFilter) {
      case LibraryFilter.mine:
        return 'Lớp học của tôi';
      case LibraryFilter.saved:
        return 'Lớp học đã tham gia';
      case LibraryFilter.all:
        return 'Tất cả lớp học';
    }
  }

  Widget _buildEmptyState() {
    String message;
    String actionLabel;
    VoidCallback onAction;

    switch (selectedFilter) {
      case LibraryFilter.mine:
        message = 'Bạn chưa tạo bộ thẻ hoặc lớp học nào';
        actionLabel = 'Tạo bộ thẻ mới';
        onAction = () => NavigationService.toCreateStudySet();
        break;
      case LibraryFilter.saved:
        message = 'Bạn chưa tham gia bộ thẻ hoặc lớp học nào';
        actionLabel = 'Tham gia bằng mã';
        onAction = onShowJoinDialog;
        break;
      case LibraryFilter.all:
        message = 'Thư viện của bạn đang trống';
        actionLabel = 'Tạo bộ thẻ mới';
        onAction = () => NavigationService.toCreateStudySet();
        break;
    }

    return EmptyStateView(
      icon: Icons.library_books,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}
