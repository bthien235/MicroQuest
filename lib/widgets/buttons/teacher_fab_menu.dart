import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/widgets/buttons/fab_menu.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget hiển thị FAB menu cho giáo viên
///
/// Có 2 options:
/// - Tạo bộ thẻ mới: Navigate đến màn hình tạo study set
/// - Thêm bộ thẻ của tôi: Hiển thị dialog chọn study sets có sẵn
class TeacherFabMenu extends StatelessWidget {
  final ClassModel classModel;
  final VoidCallback onRefresh;

  const TeacherFabMenu({
    super.key,
    required this.classModel,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return FabMenu(
      menuItems: [
        FabMenuItem(
          label: 'Tạo bộ thẻ mới',
          icon: Icons.add_circle_outline,
          onPressed: () => _handleCreateNewStudySet(context),
          backgroundColor: AppColors.success,
        ),
        FabMenuItem(
          label: 'Thêm bộ thẻ của tôi',
          icon: Icons.library_add,
          onPressed: () => _handleAddExistingStudySet(context),
          backgroundColor: AppColors.primary,
        ),
      ],
    );
  }

  Future<void> _handleCreateNewStudySet(BuildContext context) async {
    final result = await Navigator.pushNamed(
      context,
      RouteNames.createStudySet,
    );

    if (result == null || !context.mounted) return;

    if (result is LessonModel) {
      final classProvider = Provider.of<ClassProvider>(context, listen: false);
      final success = await classProvider.addLessonToClass(
        classModel.id,
        result.id,
      );

      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã thêm bộ thẻ mới vào lớp học'),
              backgroundColor: AppColors.success,
            ),
          );
          onRefresh();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                classProvider.errorMessage ?? 'Lỗi khi thêm bộ thẻ',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleAddExistingStudySet(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final classProvider = Provider.of<ClassProvider>(context, listen: false);

    final userId = authProvider.user?.uid;
    if (userId == null) return;

    // Get available lessons using Provider method
    final availableLessons = await classProvider.getAvailableLessonsToAdd(
      classModel.id,
      userId,
    );

    if (!context.mounted) return;

    if (availableLessons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn không có bộ thẻ nào mới để thêm'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    // Show selection dialog
    final selectedLessons = <String>{};

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1F3A),
          title: const Text(
            'Thêm bộ thẻ của tôi',
            style: TextStyle(color: Colors.white),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: availableLessons.length,
              itemBuilder: (context, index) {
                final lesson = availableLessons[index];
                final isSelected = selectedLessons.contains(lesson.id);

                return CheckboxListTile(
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedLessons.add(lesson.id);
                      } else {
                        selectedLessons.remove(lesson.id);
                      }
                    });
                  },
                  title: Text(
                    lesson.title,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    '${lesson.totalCards} thuật ngữ',
                    style: AppTextStyles.caption,
                  ),
                  activeColor: AppColors.primary,
                  checkColor: AppColors.textPrimary,
                  contentPadding: EdgeInsets.zero,
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy', style: AppTextStyles.caption),
            ),
            ElevatedButton(
              onPressed: selectedLessons.isEmpty
                  ? null
                  : () async {
                      Navigator.pop(context);

                      // Add selected lessons using Provider method
                      final successCount = await classProvider
                          .addMultipleLessonsToClass(
                            classModel.id,
                            selectedLessons.toList(),
                          );

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã thêm $successCount bộ thẻ vào lớp',
                            ),
                            backgroundColor: AppColors.success,
                          ),
                        );
                        onRefresh();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primary.withValues(
                  alpha: 0.3,
                ),
              ),
              child: const Text('Thêm', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
