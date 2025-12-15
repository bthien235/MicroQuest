import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/ai_suggestion_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/ai_suggestion_result_model.dart';
import 'package:microquest/models/suggested_lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/forms/app_text_field.dart';
import 'package:microquest/widgets/buttons/primary_button.dart';
import 'package:microquest/widgets/ai_suggestion/ai_suggestion_dialog.dart';
import 'package:microquest/core/config/app_config.dart';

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

  // New lessons to be created from AI suggestion
  final List<SuggestedLesson> _newLessonsToCreate = [];

  // Local loading state for submit button to prevent flickering
  bool _isSubmitting = false;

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
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: PrimaryButton(
            text: isEditing ? 'Lưu' : 'Tạo lớp',
            onPressed: _isSubmitting ? null : _handleSubmit,
            isLoading: _isSubmitting,
          ),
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
                          _buildAIButtons(),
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

                    if (_selectedLessons.isEmpty && _newLessonsToCreate.isEmpty)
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Existing lessons
                          if (_selectedLessons.isNotEmpty) ...[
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
                          // New lessons from AI suggestion
                          if (_newLessonsToCreate.isNotEmpty) ...[
                            if (_selectedLessons.isNotEmpty)
                              const SizedBox(height: 16),
                            Text(
                              'Học phần mới từ AI (${_newLessonsToCreate.length})',
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _newLessonsToCreate.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final newLesson = _newLessonsToCreate[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1A1F3A),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.primary.withValues(alpha: 0.3),
                                    ),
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
                                        Icons.auto_awesome,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    title: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            newLesson.title,
                                            style: AppTextStyles.body1.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            'Mới',
                                            style: AppTextStyles.caption.copyWith(
                                              color: AppColors.primary,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Text(
                                      '${newLesson.cardCount} thẻ • Sẽ được tạo khi lưu',
                                      style: AppTextStyles.caption,
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                        color: AppColors.error,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _newLessonsToCreate.removeAt(index);
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return; // Prevent double submit

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final classProvider = Provider.of<ClassProvider>(context, listen: false);

    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để tiếp tục')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final isEditing = widget.classToEdit != null;

    try {
      if (isEditing) {
        // Update existing class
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

            // Add selected existing lessons to the class
            if (_selectedLessons.isNotEmpty) {
              for (var lesson in _selectedLessons) {
                await classProvider.addLessonToClass(newClass.id, lesson.id);
              }
            }

            // Create new lessons from AI suggestion and add to class
            if (_newLessonsToCreate.isNotEmpty) {
              final lessonProvider = Provider.of<LessonProvider>(
                context,
                listen: false,
              );
              
              for (var suggestedLesson in _newLessonsToCreate) {
                // Convert SuggestedCard to CardModel
                final cards = suggestedLesson.cards.asMap().entries.map((entry) => CardModel(
                  id: '', // Will be generated by Firebase
                  front: entry.value.front,
                  back: entry.value.back,
                  order: entry.key,
                  difficulty: 'easy',
                )).toList();

                // Create the lesson with cards
                final lessonSuccess = await lessonProvider.createLessonWithCards(
                  title: suggestedLesson.title,
                  description: suggestedLesson.description,
                  creatorId: authProvider.user!.uid,
                  isPublic: false,
                  tags: [],
                  cards: cards,
                );

                // Find the newly created lesson and add to class
                if (lessonSuccess) {
                  // Get the latest lesson with matching title
                  final createdLesson = lessonProvider.userLessons.firstWhere(
                    (l) => l.title == suggestedLesson.title,
                    orElse: () => lessonProvider.userLessons.reduce(
                      (curr, next) =>
                          curr.createdAt.isAfter(next.createdAt) ? curr : next,
                    ),
                  );
                  await classProvider.addLessonToClass(newClass.id, createdLesson.id);
                }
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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã thêm bộ thẻ "${result.title}" vào lớp'),
            backgroundColor: AppColors.success,
          ),
        );
      }

      // Also refresh available lessons list
      _loadAvailableLessons();
    }
  }

  /// Build AI buttons section (Upload document + AI suggestion)
  Widget _buildAIButtons() {
    return Consumer<AISuggestionProvider>(
      builder: (context, aiProvider, child) {
        final isProcessing = aiProvider.suggestionState.isLoading;
        final hasUploadedFile = aiProvider.hasUploadedFile;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Upload document button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessing ? null : _handleUploadDocument,
                    icon: Icon(
                      hasUploadedFile ? Icons.check_circle : Icons.upload_file,
                      color: hasUploadedFile
                          ? AppColors.success
                          : AppColors.textPrimary,
                      size: 20,
                    ),
                    label: Text(
                      hasUploadedFile ? 'Đã tải file' : 'Tải tài liệu',
                      style: AppTextStyles.body1.copyWith(
                        color: hasUploadedFile
                            ? AppColors.success
                            : AppColors.textPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingMedium,
                      ),
                      side: BorderSide(
                        color: hasUploadedFile
                            ? AppColors.success
                            : AppColors.borderTransparent,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusSmall),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // AI suggestion button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessing ? null : _handleAISuggestion,
                    icon: isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryLight,
                            ),
                          )
                        : const Icon(
                            Icons.auto_awesome,
                            color: AppColors.primaryLight,
                            size: 20,
                          ),
                    label: Text(
                      isProcessing ? 'Đang xử lý...' : 'Gợi ý AI',
                      style: AppTextStyles.body1,
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingMedium,
                      ),
                      side: BorderSide(
                        color: AppColors.primaryLight.withValues(alpha: 0.5),
                      ),
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusSmall),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Show uploaded file info
            if (hasUploadedFile && aiProvider.uploadedFile != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.description,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        aiProvider.uploadedFile!.name,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        aiProvider.clearUploadedFile();
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            // Show progress message
            if (isProcessing && aiProvider.progressMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  aiProvider.progressMessage!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            // Show error message
            if (aiProvider.suggestionState.isError)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  aiProvider.suggestionState.errorMessage ?? 'Có lỗi xảy ra',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Handle upload document button press
  Future<void> _handleUploadDocument() async {
    // Check if Gemini API is configured
    if (!AppConfig.isGeminiConfigured) {
      _showApiKeyNotConfiguredDialog();
      return;
    }

    final aiProvider = Provider.of<AISuggestionProvider>(
      context,
      listen: false,
    );

    final success = await aiProvider.pickAndParseDocument();

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã tải tài liệu thành công'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (!success && mounted && aiProvider.suggestionState.isError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            aiProvider.suggestionState.errorMessage ?? 'Không thể đọc tài liệu',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  /// Handle AI suggestion button press
  Future<void> _handleAISuggestion() async {
    // Check if Gemini API is configured
    if (!AppConfig.isGeminiConfigured) {
      _showApiKeyNotConfiguredDialog();
      return;
    }

    final aiProvider = Provider.of<AISuggestionProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để sử dụng tính năng này'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Determine content to analyze
    String? contentToAnalyze;

    // Priority: uploaded file content > form content
    if (aiProvider.hasExtractedContent) {
      contentToAnalyze = aiProvider.extractedContent;
    } else {
      // Use form content if available
      final className = _classNameController.text.trim();
      final description = _descriptionController.text.trim();

      if (className.isNotEmpty || description.isNotEmpty) {
        contentToAnalyze = '''
Tên lớp học: $className
Mô tả: $description
''';
      }
    }

    if (contentToAnalyze == null || contentToAnalyze.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Vui lòng tải tài liệu hoặc nhập thông tin lớp học trước',
          ),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    // Generate suggestion
    final success = await aiProvider.generateSuggestion(
      userId: authProvider.user!.uid,
      additionalContent: contentToAnalyze,
    );

    if (success && mounted && aiProvider.hasSuggestion) {
      // Show suggestion dialog
      final result = await AISuggestionDialog.show(
        context,
        suggestion: aiProvider.suggestion!,
      );

      if (result != null && mounted) {
        _applySuggestion(result);
      }
    } else if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            aiProvider.suggestionState.errorMessage ?? 'Không thể tạo gợi ý',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  /// Apply AI suggestion to form
  void _applySuggestion(AISuggestionResult suggestion) {
    setState(() {
      // Apply class name and description
      _classNameController.text = suggestion.suggestedClassName;
      _descriptionController.text = suggestion.suggestedDescription;

      // Clear previous new lessons to create
      _newLessonsToCreate.clear();

      // Process suggested lessons
      for (final suggestedLesson in suggestion.suggestedLessons) {
        if (suggestedLesson.isExisting && suggestedLesson.existingLessonId != null) {
          // Find existing lesson and add to selected
          final existingLesson = _availableLessons.firstWhere(
            (l) => l.id == suggestedLesson.existingLessonId,
            orElse: () => LessonModel(
              id: suggestedLesson.existingLessonId!,
              title: suggestedLesson.title,
              description: suggestedLesson.description,
              creatorId: '',
              isPublic: false,
              tags: [],
              totalCards: suggestedLesson.cardCount,
              studyCount: 0,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          // Avoid duplicates (Requirement 5.5)
          if (!_selectedLessons.any((l) => l.id == existingLesson.id)) {
            _selectedLessons.add(existingLesson);
          }
        } else {
          // New lesson to be created
          _newLessonsToCreate.add(suggestedLesson);
        }
      }
    });

    // Clear AI provider state
    Provider.of<AISuggestionProvider>(context, listen: false).clearSuggestion();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã áp dụng gợi ý: ${suggestion.existingLessonCount} lesson có sẵn, ${suggestion.newLessonCount} lesson mới',
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  /// Show dialog when API key is not configured
  void _showApiKeyNotConfiguredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text(
          'Chưa cấu hình API',
          style: AppTextStyles.heading3,
        ),
        content: const Text(
          'Tính năng AI cần cấu hình Gemini API key. Vui lòng liên hệ quản trị viên để được hỗ trợ.',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
