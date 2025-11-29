import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/forms/app_text_field.dart';
import 'package:microquest/widgets/buttons/primary_button.dart';

import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

class CreateClassScreen extends StatefulWidget {
  final ClassModel? classToEdit;

  const CreateClassScreen({super.key, this.classToEdit});

  @override
  State<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends State<CreateClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _classNameController = TextEditingController();
  final _descriptionController = TextEditingController();

  // List of selected lessons (study sets)
  final List<LessonModel> _selectedLessons = [];

  // Available lessons for selection
  List<LessonModel> _availableLessons = [];
  bool _isLoadingLessons = false;
  bool _isInitLoading = false;

  @override
  void initState() {
    super.initState();
    // Load available lessons when screen inits
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAvailableLessons();
      _initEditMode();
    });
  }

  Future<void> _initEditMode() async {
    if (widget.classToEdit != null) {
      setState(() {
        _isInitLoading = true;
      });

      _classNameController.text = widget.classToEdit!.name;
      _descriptionController.text = widget.classToEdit!.description;

      // Load existing lessons
      if (widget.classToEdit!.lessonIds.isNotEmpty) {
        final lessonProvider = Provider.of<LessonProvider>(
          context,
          listen: false,
        );
        await lessonProvider.fetchLessonsByIds(widget.classToEdit!.lessonIds);

        if (mounted) {
          setState(() {
            // Use classLessons which contains the lessons we just fetched
            _selectedLessons.addAll(lessonProvider.classLessons);
          });
        }
      }

      if (mounted) {
        setState(() {
          _isInitLoading = false;
        });
      }
    }
  }

  Future<void> _loadAvailableLessons() async {
    setState(() {
      _isLoadingLessons = true;
    });

    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user != null) {
      await lessonProvider.fetchLessonsByCreator(authProvider.user!.uid);
      if (mounted) {
        setState(() {
          _availableLessons = lessonProvider.userLessons;
          _isLoadingLessons = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoadingLessons = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _classNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showAddLessonModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.primaryBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setModalState) {
                // Filter out already selected lessons
                final lessonsToAdd = _availableLessons
                    .where(
                      (lesson) => !_selectedLessons.any(
                        (selected) => selected.id == lesson.id,
                      ),
                    )
                    .toList();

                return Column(
                  children: [
                    Container(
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
                    ),
                    if (_isLoadingLessons)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (lessonsToAdd.isEmpty)
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.folder_open,
                                color: AppColors.textSecondary,
                                size: 48,
                              ),
                              const SizedBox(height: AppDimensions.paddingLarge),
                              const Text(
                                'Không có học phần nào khả dụng',
                                style: AppTextStyles.body2,
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text('Tạo học phần mới'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: lessonsToAdd.length,
                          itemBuilder: (context, index) {
                            final lesson = lessonsToAdd[index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: Container(
                                width: 48,
                                height: 48,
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
                                onPressed: () {
                                  setState(() {
                                    _selectedLessons.add(lesson);
                                  });
                                  setModalState(
                                    () {},
                                  ); // Refresh modal to remove added item
                                },
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.classToEdit != null;

    return AppScaffold(
      title: isEditing ? 'Chỉnh sửa lớp học' : 'Tạo lớp học mới',
      actions: [
        Consumer<ClassProvider>(
          builder: (context, classProvider, child) {
            final isLoading =
                classProvider.isCreating || classProvider.isUpdating;

            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: PrimaryButton(
                text: isEditing ? 'Lưu' : 'Tạo lớp',
                onPressed: _handleSubmit,
                isLoading: isLoading,
              ),
            );
          },
        ),
      ],
      body: _isInitLoading
          ? const LoadingIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Class Info Section
                    Container(
                      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Thông tin lớp học',
                            style: AppTextStyles.heading2,
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            controller: _classNameController,
                            labelText: 'Tên lớp học',
                            hintText: 'Ví dụ: Tiếng Anh Giao Tiếp K12',
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Vui lòng nhập tên lớp học';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            controller: _descriptionController,
                            labelText: 'Mô tả (tùy chọn)',
                            hintText: 'Mô tả ngắn gọn về lớp học...',
                            maxLines: 3,
                          ),
                          const SizedBox(height: 20),

                          // Upload and AI Buttons
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Tính năng tải tài liệu đang phát triển',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.upload_file,
                                    color: AppColors.textPrimary,
                                    size: 20,
                                  ),
                                  label: const Text(
                                    'Tải tài liệu',
                                    style: AppTextStyles.body1,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppDimensions.paddingMedium,
                                    ),
                                    side: BorderSide(
                                      color: AppColors.borderTransparent,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Tính năng AI đang phát triển',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.auto_awesome,
                                    color: AppColors.primaryLight,
                                    size: 20,
                                  ),
                                  label: const Text(
                                    'Gợi ý AI',
                                    style: AppTextStyles.body1,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppDimensions.paddingMedium,
                                    ),
                                    side: BorderSide(
                                      color: AppColors.primaryLight.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                    backgroundColor: AppColors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Study Sets Section
                    Row(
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
                                onPressed: _showAddLessonModal,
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
                                onPressed: _navigateToCreateStudySet,
                                icon: const Icon(
                                  Icons.create_new_folder_outlined,
                                  size: 18,
                                ),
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
                    ),
                    const SizedBox(height: 12),

                    if (_selectedLessons.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: const EmptyStateView(
                          icon: Icons.folder_copy_outlined,
                          message: 'Chưa có học phần nào',
                          description:
                              'Thêm học phần để học viên có thể bắt đầu học',
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _selectedLessons.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final lesson = _selectedLessons[index];
                          final authProvider = Provider.of<AuthProvider>(
                            context,
                            listen: false,
                          );
                          return Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1F3A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderTransparent),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(AppDimensions.paddingMedium),
                              leading: Container(
                                width: 48,
                                height: 48,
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
                                '${lesson.totalCards} thẻ • ${lesson.creatorId == authProvider.user?.uid ? "Bạn tạo" : "Được chia sẻ"}',
                                style: AppTextStyles.caption,
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  color: AppColors.error,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _selectedLessons.removeAt(index);
                                  });
                                },
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final classProvider = Provider.of<ClassProvider>(context, listen: false);

    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để tiếp tục')),
      );
      return;
    }

    final isEditing = widget.classToEdit != null;

    if (isEditing) {
      // Update existing class
      try {
        await classProvider.updateClass(
          classId: widget.classToEdit!.id,
          name: _classNameController.text.trim(),
          description: _descriptionController.text.trim(),
        );

        // Handle lessons changes
        final currentLessonIds = widget.classToEdit!.lessonIds;
        final newLessonIds = _selectedLessons.map((l) => l.id).toList();

        // Find lessons to add
        final toAdd = newLessonIds
            .where((id) => !currentLessonIds.contains(id))
            .toList();
        // Find lessons to remove
        final toRemove = currentLessonIds
            .where((id) => !newLessonIds.contains(id))
            .toList();

        for (var id in toAdd) {
          await classProvider.addLessonToClass(widget.classToEdit!.id, id);
        }

        for (var id in toRemove) {
          await classProvider.removeLessonFromClass(widget.classToEdit!.id, id);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã cập nhật lớp học!'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true); // Return true to indicate update
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${classProvider.errorMessage}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } else {
      // Create new class
      final success = await classProvider.createClass(
        name: _classNameController.text.trim(),
        description: _descriptionController.text.trim(),
        teacherId: authProvider.user!.uid,
        teacherName: authProvider.user!.displayName,
      );

      if (success) {
        // Find the newly created class to add lessons
        final classes = classProvider.teacherClasses;
        if (classes.isNotEmpty) {
          // Sort by createdAt descending to get the newest
          final newClass = classes.reduce(
            (curr, next) =>
                curr.createdAt.isAfter(next.createdAt) ? curr : next,
          );

          // Add selected lessons to the class
          if (_selectedLessons.isNotEmpty) {
            for (var lesson in _selectedLessons) {
              await classProvider.addLessonToClass(newClass.id, lesson.id);
            }
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tạo lớp học thành công!'),
                backgroundColor: AppColors.success,
              ),
            );
            // Navigate to class details
            Navigator.of(context).pushReplacementNamed(
              RouteNames.classDetails,
              arguments: newClass,
            );
          }
        } else {
          // Fallback if something went wrong finding the class
          if (mounted) Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: ${classProvider.errorMessage}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _navigateToCreateStudySet() async {
    final result = await Navigator.pushNamed(
      context,
      RouteNames.createStudySet,
    );

    if (result != null && result is LessonModel) {
      setState(() {
        _selectedLessons.add(result);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã thêm bộ thẻ "${result.title}" vào lớp'),
          backgroundColor: AppColors.success,
        ),
      );

      // Also refresh available lessons list
      _loadAvailableLessons();
    }
  }
}
