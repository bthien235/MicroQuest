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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLessonsBasedOnFilter();
      _fetchClasses();
    });
  }

  void _fetchLessonsBasedOnFilter() {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    switch (selectedFilter) {
      case LibraryFilter.mine:
        if (authProvider.user != null) {
          lessonProvider.fetchLessonsByCreator(authProvider.user!.uid);
        }
        break;
      case LibraryFilter.discover:
        lessonProvider.fetchPublicLessons();
        break;
      case LibraryFilter.saved:
        lessonProvider.fetchLessons();
        break;
    }
  }

  void _fetchClasses() {
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user != null) {
      classProvider.fetchClassesByMember(authProvider.user!.uid);
      classProvider.fetchClassesByTeacher(authProvider.user!.uid);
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
                      final lessonCount = selectedFilter == LibraryFilter.mine
                          ? lessonProvider.userLessons.length
                          : selectedFilter == LibraryFilter.discover
                          ? lessonProvider.publicLessons.length
                          : lessonProvider.lessons.length;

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
                              '$lessonCount bộ',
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
                      child: const TextField(
                        style: AppTextStyles.body1,
                        decoration: InputDecoration(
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
                        _fetchLessonsBasedOnFilter();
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
                  final lessonCount = selectedFilter == LibraryFilter.mine
                      ? lessonProvider.userLessons.length
                      : selectedFilter == LibraryFilter.discover
                      ? lessonProvider.publicLessons.length
                      : lessonProvider.lessons.length;

                  final Set<String> uniqueClassIds = {};
                  for (var classModel in classProvider.teacherClasses) {
                    uniqueClassIds.add(classModel.id);
                  }
                  for (var classModel in classProvider.memberClasses) {
                    uniqueClassIds.add(classModel.id);
                  }
                  final classCount = uniqueClassIds.length;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$lessonCount bộ • $classCount lớp',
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

            // Study sets and classes sections
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Study sets section
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingMedium,
                      ),
                      child: Consumer<LessonProvider>(
                        builder: (context, lessonProvider, child) {
                          final lessonCount =
                              selectedFilter == LibraryFilter.mine
                              ? lessonProvider.userLessons.length
                              : selectedFilter == LibraryFilter.discover
                              ? lessonProvider.publicLessons.length
                              : lessonProvider.lessons.length;

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Bộ thẻ của tôi',
                                style: AppTextStyles.heading3,
                              ),
                              Text(
                                '$lessonCount bộ thẻ',
                                style: AppTextStyles.body2,
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceSmall),

                    // Study sets grid
                    Consumer<LessonProvider>(
                      builder: (context, lessonProvider, child) {
                        if (lessonProvider.isLoading) {
                          return const LoadingIndicator();
                        }

                        if (lessonProvider.errorMessage != null) {
                          return ErrorView(
                            message: lessonProvider.errorMessage!,
                            onRetry: _fetchLessonsBasedOnFilter,
                          );
                        }

                        final lessons = selectedFilter == LibraryFilter.mine
                            ? lessonProvider.userLessons
                            : selectedFilter == LibraryFilter.discover
                            ? lessonProvider.publicLessons
                            : lessonProvider.lessons;

                        if (lessons.isEmpty) {
                          return EmptyStateView(
                            icon: Icons.style,
                            message: 'Không có bộ thẻ nào',
                            actionLabel: 'Tạo bộ thẻ mới',
                            onAction: () {
                              NavigationService.toCreateStudySet();
                            },
                          );
                        }

                        return Padding(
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
                                onTap: () {
                                  NavigationService.toLearningModes(lesson);
                                },
                              );
                            }).toList(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: AppDimensions.spaceLarge),

                    // Classes section
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingLarge,
                      ),
                      child: Consumer<ClassProvider>(
                        builder: (context, classProvider, child) {
                          final Set<String> uniqueClassIds = {};
                          for (var classModel in classProvider.teacherClasses) {
                            uniqueClassIds.add(classModel.id);
                          }
                          for (var classModel in classProvider.memberClasses) {
                            uniqueClassIds.add(classModel.id);
                          }

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Lớp học', style: AppTextStyles.heading3),
                              Text(
                                '${uniqueClassIds.length} lớp học',
                                style: AppTextStyles.body2,
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceSmall),

                    // Classes list
                    Consumer<ClassProvider>(
                      builder: (context, classProvider, child) {
                        if (classProvider.isLoading) {
                          return const LoadingIndicator();
                        }

                        if (classProvider.errorMessage != null) {
                          return ErrorView(
                            message: classProvider.errorMessage!,
                            onRetry: _fetchClasses,
                          );
                        }

                        // Combine teacher classes and member classes, remove duplicates
                        final Set<String> uniqueClassIds = {};
                        final List<ClassModel> allClasses = [];

                        for (var classModel in classProvider.teacherClasses) {
                          if (!uniqueClassIds.contains(classModel.id)) {
                            uniqueClassIds.add(classModel.id);
                            allClasses.add(classModel);
                          }
                        }

                        for (var classModel in classProvider.memberClasses) {
                          if (!uniqueClassIds.contains(classModel.id)) {
                            uniqueClassIds.add(classModel.id);
                            allClasses.add(classModel);
                          }
                        }

                        if (allClasses.isEmpty) {
                          return EmptyStateView(
                            icon: Icons.school,
                            message: 'Không có lớp học nào',
                            actionLabel: 'Tạo lớp học mới',
                            onAction: () {
                              NavigationService.toCreateClass();
                            },
                          );
                        }

                        return Column(
                          children: allClasses.map((classModel) {
                            return ClassCard(
                              classModel: classModel,
                              onTap: () {
                                NavigationService.toClassDetails(classModel);
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: AppDimensions.spaceLarge),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FabMenu(
        menuItems: [
          FabMenuItem(
            icon: Icons.group_add,
            label: 'Tham gia lớp',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tham gia lớp học'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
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
}
