import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/widgets/cards/class_card.dart';
import 'package:microquest/widgets/cards/study_set_card.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/error_view.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/buttons/fab_menu.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/enums/library_filter.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  LibraryFilter selectedFilter = LibraryFilter.mine;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchData() {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user != null) {
      final userId = authProvider.user!.uid;
      // Fetch user's created lessons
      lessonProvider.fetchLessonsByCreator(userId);
      // Fetch saved lessons
      lessonProvider.fetchSavedLessons();
      // Fetch classes
      classProvider.fetchClassesByMember(userId);
      classProvider.fetchClassesByTeacher(userId);
    }
  }


  /// Get lessons based on current filter
  List<LessonModel> _getFilteredLessons(LessonProvider lessonProvider) {
    switch (selectedFilter) {
      case LibraryFilter.mine:
        return lessonProvider.userLessons;
      case LibraryFilter.saved:
        return lessonProvider.savedLessons;
      case LibraryFilter.all:
        // Combine user lessons and saved lessons, remove duplicates
        final Set<String> uniqueIds = {};
        final List<LessonModel> allLessons = [];

        for (var lesson in lessonProvider.userLessons) {
          if (!uniqueIds.contains(lesson.id)) {
            uniqueIds.add(lesson.id);
            allLessons.add(lesson);
          }
        }

        for (var lesson in lessonProvider.savedLessons) {
          if (!uniqueIds.contains(lesson.id)) {
            uniqueIds.add(lesson.id);
            allLessons.add(lesson);
          }
        }

        return allLessons;
    }
  }

  /// Get classes based on current filter
  List<ClassModel> _getFilteredClasses(ClassProvider classProvider) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.uid;

    switch (selectedFilter) {
      case LibraryFilter.mine:
        // Only classes created by user (teacher)
        return classProvider.teacherClasses;
      case LibraryFilter.saved:
        // Only classes joined (member but not teacher)
        return classProvider.memberClasses.where((c) => c.teacherId != userId).toList();
      case LibraryFilter.all:
        // All classes (both created and joined)
        final Set<String> uniqueIds = {};
        final List<ClassModel> allClasses = [];

        for (var classModel in classProvider.teacherClasses) {
          if (!uniqueIds.contains(classModel.id)) {
            uniqueIds.add(classModel.id);
            allClasses.add(classModel);
          }
        }

        for (var classModel in classProvider.memberClasses) {
          if (!uniqueIds.contains(classModel.id)) {
            uniqueIds.add(classModel.id);
            allClasses.add(classModel);
          }
        }

        return allClasses;
    }
  }

  void _showJoinDialog() {
    final codeController = TextEditingController();
    String selectedType = 'class'; // 'class' or 'lesson'

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          title: const Text(
            'Tham gia bằng mã',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chọn loại:',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimensions.spaceSmall),
              Row(
                children: [
                  Expanded(
                    child: _buildTypeOption(
                      label: 'Lớp học',
                      icon: Icons.school,
                      isSelected: selectedType == 'class',
                      onTap: () => setDialogState(() => selectedType = 'class'),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSmall),
                  Expanded(
                    child: _buildTypeOption(
                      label: 'Bộ thẻ',
                      icon: Icons.style,
                      isSelected: selectedType == 'lesson',
                      onTap: () => setDialogState(() => selectedType = 'lesson'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceDefault),
              TextField(
                controller: codeController,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  letterSpacing: 2,
                ),
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'Nhập mã chia sẻ',
                  hintStyle: const TextStyle(color: AppColors.textHint),
                  filled: true,
                  fillColor: AppColors.secondaryBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: Icon(
                    selectedType == 'class' ? Icons.school : Icons.style,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Hủy',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final code = codeController.text.trim().toUpperCase();
                if (code.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vui lòng nhập mã')),
                  );
                  return;
                }
                Navigator.pop(context);
                _joinByCode(code, selectedType);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Tham gia'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.2) : AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: AppDimensions.iconLarge,
            ),
            const SizedBox(height: AppDimensions.spaceSmall),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _joinByCode(String code, String type) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.uid;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập')),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    if (type == 'class') {
      final classProvider = Provider.of<ClassProvider>(context, listen: false);
      final result = await classProvider.joinClassByCode(code, userId);

      if (!mounted) return;
      Navigator.pop(context); // Close loading

      if (result != null) {
        if (classProvider.errorMessage == 'Bạn đã là thành viên của lớp này') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bạn đã là thành viên của lớp này'),
              backgroundColor: Colors.orange,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Đã tham gia lớp "${result.name}"'),
              backgroundColor: Colors.green,
            ),
          );
          // Switch to saved filter to show joined class
          setState(() {
            selectedFilter = LibraryFilter.saved;
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(classProvider.errorMessage ?? 'Lỗi khi tham gia lớp'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
      final result = await lessonProvider.saveLessonByCode(code, userId);

      if (!mounted) return;
      Navigator.pop(context); // Close loading

      if (result != null) {
        if (lessonProvider.errorMessage == 'Bạn đã lưu bộ thẻ này rồi') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bạn đã lưu bộ thẻ này rồi'),
              backgroundColor: Colors.orange,
            ),
          );
        } else if (lessonProvider.errorMessage == 'Đây là bộ thẻ của bạn') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đây là bộ thẻ của bạn'),
              backgroundColor: Colors.orange,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Đã lưu bộ thẻ "${result.title}"'),
              backgroundColor: Colors.green,
            ),
          );
          // Switch to saved filter to show saved lesson
          setState(() {
            selectedFilter = LibraryFilter.saved;
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(lessonProvider.errorMessage ?? 'Lỗi khi lưu bộ thẻ'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingLarge,
                AppDimensions.paddingMedium,
                AppDimensions.paddingLarge,
                AppDimensions.paddingSmall,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.library_books,
                        color: AppColors.textPrimary,
                        size: AppDimensions.iconLarge,
                      ),
                      SizedBox(width: AppDimensions.spaceSmall),
                      Text('Thư viện', style: AppTextStyles.heading1),
                    ],
                  ),
                  Consumer2<LessonProvider, ClassProvider>(
                    builder: (context, lessonProvider, classProvider, child) {
                      final lessons = _getFilteredLessons(lessonProvider);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.paddingSmall,
                          vertical: AppDimensions.paddingXSmall,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryBackground,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusCircular,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.book,
                              color: AppColors.warning,
                              size: AppDimensions.iconSmall,
                            ),
                            const SizedBox(width: AppDimensions.paddingXSmall),
                            Text(
                              '${lessons.length} bộ',
                              style: AppTextStyles.buttonSmall,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.secondaryBackground,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusSmall,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: AppTextStyles.body1,
                        decoration: const InputDecoration(
                          hintText: 'Tìm bộ thẻ, lớp học...',
                          hintStyle: AppTextStyles.body2,
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.textHint,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingMedium,
                            vertical: AppDimensions.paddingSmall,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSmall),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBackground,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSmall,
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.tune,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () {
                        // Show filter options
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.spaceDefault),

            // Filter tabs
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
              ),
              child: Row(
                children: LibraryFilter.values.map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      right: AppDimensions.spaceSmall,
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.paddingMedium,
                          vertical: AppDimensions.paddingSmall,
                        ),
                        decoration: BoxDecoration(
                          color: selectedFilter == filter
                              ? AppColors.secondaryBackground
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusCircular,
                          ),
                          border: Border.all(
                            color: selectedFilter == filter
                                ? AppColors.success
                                : AppColors.borderLight,
                          ),
                        ),
                        child: Text(
                          filter.displayName,
                          style: AppTextStyles.body3.copyWith(
                            color: selectedFilter == filter
                                ? AppColors.success
                                : AppColors.textSecondary,
                            fontWeight: selectedFilter == filter
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: AppDimensions.spaceDefault),

            // Stats row
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
              ),
              child: Consumer2<LessonProvider, ClassProvider>(
                builder: (context, lessonProvider, classProvider, child) {
                  final lessons = _getFilteredLessons(lessonProvider);
                  final classes = _getFilteredClasses(classProvider);

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${lessons.length} bộ • ${classes.length} lớp',
                        style: AppTextStyles.body3,
                      ),
                      TextButton(
                        onPressed: () {
                          // Show sort options
                        },
                        child: const Text(
                          'Sắp xếp',
                          style: AppTextStyles.body3,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: AppDimensions.spaceDefault),

            // Content
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      floatingActionButton: FabMenu(
        menuItems: [
          FabMenuItem(
            icon: Icons.group_add,
            label: 'Tham gia',
            onPressed: _showJoinDialog,
          ),
          FabMenuItem(
            icon: Icons.school,
            label: 'Tạo lớp',
            onPressed: () {
              NavigationService.toCreateClass();
            },
          ),
          FabMenuItem(
            icon: Icons.style,
            label: 'Tạo bộ thẻ',
            onPressed: () {
              NavigationService.toCreateStudySet();
            },
          ),
        ],
      ),
    );
  }


  Widget _buildContent() {
    return Consumer2<LessonProvider, ClassProvider>(
      builder: (context, lessonProvider, classProvider, child) {
        if (lessonProvider.isLoading || classProvider.isLoading) {
          return const LoadingIndicator();
        }

        if (lessonProvider.errorMessage != null) {
          return ErrorView(
            message: lessonProvider.errorMessage!,
            onRetry: _fetchData,
          );
        }

        final lessons = _getFilteredLessons(lessonProvider);
        final classes = _getFilteredClasses(classProvider);

        if (lessons.isEmpty && classes.isEmpty) {
          return _buildEmptyState();
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Study sets section
              if (lessons.isNotEmpty) ...[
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
                        '${lessons.length} bộ thẻ',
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
                    children: lessons.map((lesson) {
                      return StudySetCard(
                        icon: Icons.style,
                        title: lesson.title,
                        subtitle: '${lesson.totalCards} thẻ',
                        progress: 0.0,
                        cardCount: lesson.totalCards,
                        onTap: () async {
                          final result = await NavigationService.toLearningModes(lesson);
                          // Refresh if lesson was deleted
                          if (result == true && mounted) {
                            _fetchData();
                          }
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLarge),
              ],

              // Classes section
              if (classes.isNotEmpty) ...[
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
                        '${classes.length} lớp học',
                        style: AppTextStyles.body2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceSmall),
                Column(
                  children: classes.map((classModel) {
                    return ClassCard(
                      classModel: classModel,
                      onTap: () async {
                        final result = await NavigationService.toClassDetails(classModel);
                        // Refresh if class was modified (deleted/left)
                        if (result == true && mounted) {
                          _fetchData();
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
      },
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
        onAction = _showJoinDialog;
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
