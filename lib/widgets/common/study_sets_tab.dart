import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/error_view.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/cards/study_set_card.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget hiển thị tab danh sách study sets trong lớp
///
/// Hiển thị:
/// - Loading state khi đang tải
/// - Error state khi có lỗi
/// - Empty state khi chưa có study set
/// - Danh sách study sets với StudySetCard
class StudySetsTab extends StatelessWidget {
  final ClassModel classModel;
  final bool isTeacher;
  final VoidCallback onRefresh;

  const StudySetsTab({
    super.key,
    required this.classModel,
    required this.isTeacher,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LessonProvider>(
      builder: (context, lessonProvider, child) {
        // Loading state
        if (lessonProvider.isLoadingClassLessons) {
          return const LoadingIndicator();
        }

        // Error state
        if (lessonProvider.errorMessage != null) {
          return ErrorView(
            message: lessonProvider.errorMessage!,
            onRetry: () {
              Provider.of<LessonProvider>(
                context,
                listen: false,
              ).fetchLessonsByIds(classModel.lessonIds);
            },
          );
        }

        final lessons = lessonProvider.classLessons;

        // Empty state
        if (lessons.isEmpty) {
          return EmptyStateView(
            icon: Icons.style,
            message: 'Chưa có bộ thẻ nào trong lớp học này',
            actionLabel: isTeacher ? 'Thêm bộ thẻ' : null,
            onAction: isTeacher
                ? () => _handleCreateNewStudySet(context)
                : null,
          );
        }

        // Success state - show list
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: AppDimensions.spaceDialogLarge * 2),
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              final lesson = lessons[index];
              return Dismissible(
                key: Key('lesson_${lesson.id}'),
                direction: isTeacher 
                    ? DismissDirection.endToStart 
                    : DismissDirection.none,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: AppDimensions.spaceLarge),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: AppColors.textPrimary,
                  ),
                ),
                confirmDismiss: (direction) async {
                  return await _showRemoveLessonDialog(context, lesson.title);
                },
                onDismissed: (direction) async {
                  await _handleRemoveLesson(context, lesson.id);
                },
                child: StudySetCard(
                  icon: Icons.style,
                  title: lesson.title,
                  subtitle: '${lesson.totalCards} thẻ',
                  progress: 0.0,
                  cardCount: lesson.totalCards,
                  compact: true,
                  onTap: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      RouteNames.learningModes,
                      arguments: {
                        'lesson': lesson,
                        'fromClass': true,
                        'classId': classModel.id,
                      },
                    );
                    // Refresh if lesson was deleted
                    if (result == true && context.mounted) {
                      onRefresh();
                    }
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _handleCreateNewStudySet(BuildContext context) async {
    // Navigate to create study set screen
    final result = await Navigator.pushNamed(
      context,
      RouteNames.createStudySet,
    );

    // Refresh if study set was created
    if (result != null) {
      onRefresh();
    }
  }

  Future<bool?> _showRemoveLessonDialog(BuildContext context, String lessonTitle) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        title: Text(
          'Xóa bộ thẻ khỏi lớp',
          style: AppTextStyles.heading3,
        ),
        content: Text(
          'Bạn có chắc chắn muốn xóa "$lessonTitle" khỏi lớp học này?',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy', style: AppTextStyles.body2),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRemoveLesson(BuildContext context, String lessonId) async {
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    
    final success = await classProvider.removeLessonFromClass(
      classModel.id,
      lessonId,
    );

    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã xóa bộ thẻ khỏi lớp'),
            backgroundColor: AppColors.success,
          ),
        );
        onRefresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              classProvider.errorMessage ?? 'Lỗi khi xóa bộ thẻ',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
