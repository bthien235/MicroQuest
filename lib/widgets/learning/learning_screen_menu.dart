import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/widgets/common/confirmation_dialog.dart';
import 'package:microquest/widgets/dialogs/share_code_dialog.dart';
import 'package:microquest/screens/library/create_studyset_screen.dart';

/// Widget hiển thị menu actions cho Learning Screen
class LearningScreenMenu extends StatelessWidget {
  final LessonModel lesson;
  final bool fromClass;
  final VoidCallback onLessonUpdated;

  const LearningScreenMenu({
    super.key,
    required this.lesson,
    required this.fromClass,
    required this.onLessonUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer2<LessonProvider, AuthProvider>(
      builder: (context, lessonProvider, authProvider, _) {
        final isOwner = authProvider.user?.uid == lesson.creatorId;
        
        // Check if lesson is in savedLessons list (already fetched from server)
        final isSavedLesson = lessonProvider.savedLessons
            .any((savedLesson) => savedLesson.id == lesson.id);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isOwner)
              IconButton(
                icon: const Icon(Icons.share, color: AppColors.textPrimary),
                onPressed: () => _handleShareLesson(context),
              ),
            if (isOwner || (isSavedLesson && !fromClass))
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
                color: AppColors.secondaryBackground,
                onSelected: (value) {
                  if (value == 'edit') {
                    _handleEditLesson(context);
                  } else if (value == 'delete') {
                    _handleDeleteLesson(context);
                  } else if (value == 'leave') {
                    _handleLeaveLesson(context);
                  }
                },
                itemBuilder: (BuildContext context) {
                  return _buildMenuItems(isOwner, isSavedLesson);
                },
              ),
          ],
        );
      },
    );
  }

  List<PopupMenuEntry<String>> _buildMenuItems(
    bool isOwner,
    bool isSavedLesson,
  ) {
    final items = <PopupMenuEntry<String>>[];

    if (isOwner) {
      items.addAll([
        const PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: AppColors.textPrimary),
              SizedBox(width: AppDimensions.paddingSmall),
              Text('Chỉnh sửa', style: AppTextStyles.body2),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              const Icon(Icons.delete, color: AppColors.error),
              const SizedBox(width: AppDimensions.paddingSmall),
              Text(
                'Xóa',
                style: AppTextStyles.body2.copyWith(color: AppColors.error),
              ),
            ],
          ),
        ),
      ]);
    } else if (isSavedLesson && !fromClass) {
      items.add(
        PopupMenuItem<String>(
          value: 'leave',
          child: Row(
            children: [
              const Icon(Icons.exit_to_app, color: AppColors.warning),
              const SizedBox(width: AppDimensions.paddingSmall),
              Text(
                'Rời khỏi',
                style: AppTextStyles.body2.copyWith(color: AppColors.warning),
              ),
            ],
          ),
        ),
      );
    }

    return items;
  }

  void _handleDeleteLesson(BuildContext context) async {
    await ConfirmationDialog.show(
      context: context,
      title: 'Xóa học phần?',
      message:
          'Bạn có chắc chắn muốn xóa học phần này không? Hành động này không thể hoàn tác.',
      confirmText: 'Xóa',
      cancelText: 'Hủy',
      confirmColor: AppColors.error,
      icon: Icons.delete,
      onConfirm: () async {
        final lessonProvider = Provider.of<LessonProvider>(
          context,
          listen: false,
        );
        final classProvider = Provider.of<ClassProvider>(
          context,
          listen: false,
        );
        
        // First, remove lesson from all classes
        await classProvider.removeLessonFromAllClasses(lesson.id);
        
        // Then delete the lesson
        final success = await lessonProvider.deleteLesson(lesson.id);
        
        if (context.mounted) {
          if (success) {
            // Return true to indicate lesson was deleted
            NavigationService.pop(true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã xóa học phần')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(lessonProvider.errorMessage ?? 'Lỗi khi xóa'),
              ),
            );
          }
        }
      },
    );
  }

  void _handleLeaveLesson(BuildContext context) async {
    await ConfirmationDialog.show(
      context: context,
      title: 'Rời khỏi học phần?',
      message: 'Bạn có chắc chắn muốn rời khỏi học phần này không?',
      confirmText: 'Rời khỏi',
      cancelText: 'Hủy',
      confirmColor: AppColors.warning,
      icon: Icons.exit_to_app,
      onConfirm: () async {
        final lessonProvider = Provider.of<LessonProvider>(
          context,
          listen: false,
        );
        final authProvider = Provider.of<AuthProvider>(
          context,
          listen: false,
        );
        
        if (authProvider.user != null) {
          await lessonProvider.removeSavedLesson(
            authProvider.user!.uid,
            lesson.id,
          );
          
          if (context.mounted) {
            NavigationService.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã rời khỏi học phần')),
            );
          }
        }
      },
    );
  }

  void _handleEditLesson(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateStudySetScreen(lessonToEdit: lesson),
      ),
    );

    if (result != null && context.mounted) {
      onLessonUpdated();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật bộ thẻ')),
      );
    }
  }

  void _handleShareLesson(BuildContext context) async {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Get or generate share code using provider method
    final code = await lessonProvider.generateOrGetShareCode(lesson.id);

    // Close loading dialog
    if (context.mounted) Navigator.pop(context);

    // Show share code dialog or error
    if (code != null && context.mounted) {
      ShareCodeDialog.show(
        context: context,
        code: code,
        title: 'Mã chia sẻ bộ thẻ',
        description: 'Chia sẻ mã này để người khác có thể lưu bộ thẻ của bạn:',
        onGenerateNewCode: () => lessonProvider.shareLesson(lesson.id),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lessonProvider.errorMessage ?? 'Lỗi khi tạo mã chia sẻ',
          ),
        ),
      );
    }
  }
}
