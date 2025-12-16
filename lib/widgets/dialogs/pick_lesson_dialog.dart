import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';

/// Dialog để chọn Class và Lesson cho current learning progress
/// Trả về Map với classId và lessonId nếu user chọn, null nếu cancel
class PickLessonDialog extends StatefulWidget {
  final String userId;

  const PickLessonDialog({
    super.key,
    required this.userId,
  });

  /// Show dialog và trả về kết quả
  static Future<Map<String, dynamic>?> show(
    BuildContext context, {
    required String userId,
  }) {
    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => PickLessonDialog(userId: userId),
    );
  }

  @override
  State<PickLessonDialog> createState() => _PickLessonDialogState();
}

class _PickLessonDialogState extends State<PickLessonDialog> {
  ClassModel? _selectedClass;
  LessonModel? _selectedLesson;
  bool _isLoadingLessons = false;
  List<LessonModel> _lessons = [];

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.9).clamp(280.0, 400.0);
    final dialogMaxHeight = (screenSize.height * 0.75).clamp(300.0, 500.0);

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: dialogMaxHeight),
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.school, color: AppColors.primary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Chọn bài học', style: AppTextStyles.heading3),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceDefault),
            const Divider(color: AppColors.borderLight),
            const SizedBox(height: AppDimensions.spaceDefault),

            // Content
            Flexible(
              child: _selectedClass == null
                  ? _buildClassList()
                  : _buildLessonList(),
            ),

            // Actions
            if (_selectedLesson != null) ...[
              const SizedBox(height: AppDimensions.spaceDefault),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.paddingMedium,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMedium),
                    ),
                  ),
                  child: Text(
                    'Xác nhận',
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildClassList() {
    return Consumer<ClassProvider>(
      builder: (context, classProvider, child) {
        // Lấy tất cả class của user (cả tạo và tham gia)
        final allClasses = <ClassModel>[];
        final seenIds = <String>{};

        for (final c in classProvider.teacherClasses) {
          if (!seenIds.contains(c.id)) {
            seenIds.add(c.id);
            allClasses.add(c);
          }
        }
        for (final c in classProvider.memberClasses) {
          if (!seenIds.contains(c.id)) {
            seenIds.add(c.id);
            allClasses.add(c);
          }
        }

        if (classProvider.isLoading) {
          return const Center(child: LoadingIndicator());
        }

        if (allClasses.isEmpty) {
          return const Center(
            child: Text(
              'Bạn chưa có lớp học nào',
              style: AppTextStyles.body1,
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chọn lớp học (${allClasses.length})',
              style: AppTextStyles.label.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: allClasses.length,
                itemBuilder: (context, index) {
                  final classModel = allClasses[index];
                  return _buildClassItem(classModel);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildClassItem(ClassModel classModel) {
    return InkWell(
      onTap: () => _onSelectClass(classModel),
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.class_, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classModel.name,
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${classModel.lessonIds.length} bộ thẻ',
                    style: AppTextStyles.body3.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonList() {
    if (_isLoadingLessons) {
      return const Center(child: LoadingIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back button
        InkWell(
          onTap: _onBackToClasses,
          child: Row(
            children: [
              const Icon(Icons.arrow_back, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _selectedClass!.name,
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (_lessons.isEmpty)
          const Expanded(
            child: Center(
              child: Text(
                'Lớp này chưa có bộ thẻ nào',
                style: AppTextStyles.body1,
              ),
            ),
          )
        else ...[
          Text(
            'Chọn bộ thẻ (${_lessons.length})',
            style: AppTextStyles.label.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _lessons.length,
              itemBuilder: (context, index) {
                final lesson = _lessons[index];
                return _buildLessonItem(lesson);
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLessonItem(LessonModel lesson) {
    final isSelected = _selectedLesson?.id == lesson.id;

    return InkWell(
      onTap: () => _onSelectLesson(lesson),
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.style, color: AppColors.success),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${lesson.totalCards} thẻ',
                    style: AppTextStyles.body3.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Future<void> _onSelectClass(ClassModel classModel) async {
    setState(() {
      _selectedClass = classModel;
      _selectedLesson = null;
      _isLoadingLessons = true;
    });

    try {
      final lessonProvider = context.read<LessonProvider>();
      await lessonProvider.fetchLessonsByIds(classModel.lessonIds);
      if (mounted) {
        setState(() {
          _lessons = lessonProvider.classLessons;
          _isLoadingLessons = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _lessons = [];
          _isLoadingLessons = false;
        });
      }
    }
  }

  void _onBackToClasses() {
    setState(() {
      _selectedClass = null;
      _selectedLesson = null;
      _lessons = [];
    });
  }

  void _onSelectLesson(LessonModel lesson) {
    setState(() {
      _selectedLesson = lesson;
    });
  }

  void _onConfirm() {
    if (_selectedClass != null && _selectedLesson != null) {
      Navigator.pop(context, {
        'classId': _selectedClass!.id,
        'lesson': _selectedLesson!,
      });
    }
  }
}
