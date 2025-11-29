import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/error_view.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/cards/study_set_card.dart';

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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              final lesson = lessons[index];
              return StudySetCard(
                icon: Icons.style,
                title: lesson.title,
                subtitle: '${lesson.totalCards} thẻ',
                progress: 0.0,
                cardCount: lesson.totalCards,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RouteNames.learningModes,
                    arguments: {'lesson': lesson, 'fromClass': true},
                  );
                },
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
}
