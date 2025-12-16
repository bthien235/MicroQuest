import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/models/enums/learning_mode.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/widgets/dialogs/pick_lesson_dialog.dart';
import 'package:microquest/widgets/dialogs/streak_calendar_dialog.dart';
import 'package:microquest/widgets/home/home_header.dart';
import 'package:microquest/widgets/home/home_greeting_section.dart';
import 'package:microquest/widgets/home/streak_section.dart';
import 'package:microquest/widgets/home/current_lesson_card.dart';
import 'package:microquest/widgets/home/empty_learning_path.dart';
import 'package:microquest/widgets/home/learning_path_section.dart';

/// Màn hình trang chủ hiển thị thông tin streak, bài học hiện tại và lộ trình học
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadStreakData();
  }

  void _loadStreakData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userProvider = context.read<UserProvider>();
      final uid = authProvider.user?.uid;
      if (uid != null && uid.isNotEmpty) {
        userProvider.fetchWeeklyStreakData(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final lessonProvider = context.watch<LessonProvider>();
    
    final user = userProvider.user ?? authProvider.user;
    final streakDays = userProvider.weeklyStreakData;

    return Container(
      color: AppColors.primaryBackground,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Adaptive spacing cho small screens
            final isSmallScreen = constraints.maxHeight < 600;
            final sectionSpacing = isSmallScreen ? 16.0 : 24.0;
            final smallSpacing = isSmallScreen ? 12.0 : 16.0;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HomeHeader(),
                  const HomeGreetingSection(),
                  SizedBox(height: smallSpacing),
                  StreakSection(
                    streak: user?.streak ?? 0,
                    streakDays: streakDays,
                    onViewCalendar: () => _showStreakCalendarDialog(userProvider),
                  ),
                  SizedBox(height: sectionSpacing),
                  _buildCurrentLessonCard(userProvider, lessonProvider),
                  SizedBox(height: sectionSpacing),
                  _buildLearningPathSection(userProvider),
                  SizedBox(height: sectionSpacing),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showStreakCalendarDialog(UserProvider userProvider) {
    StreakCalendarDialog.show(context, userProvider);
  }

  Widget _buildCurrentLessonCard(
    UserProvider userProvider,
    LessonProvider lessonProvider,
  ) {
    final progress = userProvider.currentLearningProgress;
    final hasProgress = progress != null;

    String title;
    String subtitle;
    double progressValue;

    if (hasProgress) {
      title = 'Chủ đề: ${progress.lessonTitle}';
      subtitle = '${progress.mode.displayName} • ${progress.currentIndex}/${progress.totalCards}';
      progressValue = progress.progressPercent;
    } else {
      final userLessons = lessonProvider.userLessons;
      if (userLessons.isNotEmpty) {
        final randomLesson = userLessons.first;
        title = 'Chủ đề: ${randomLesson.title}';
        subtitle = 'Bài học • ${randomLesson.totalCards} thẻ';
        progressValue = 0.0;
      } else {
        title = 'Chủ đề: Từ vựng cơ bản';
        subtitle = 'Bài 3 • 14/20';
        progressValue = 0.7;
      }
    }

    return CurrentLessonCard(
      title: title,
      subtitle: subtitle,
      progressValue: progressValue,
      hasProgress: hasProgress,
      onContinue: hasProgress ? _continueLearning : _startRandomLesson,
      onChangeLesson: _showPickLessonDialog,
    );
  }

  Widget _buildLearningPathSection(UserProvider userProvider) {
    final progress = userProvider.currentLearningProgress;
    final classProvider = context.watch<ClassProvider>();

    if (progress != null &&
        progress.classId != null &&
        progress.classId!.isNotEmpty) {
      try {
        final classModel = classProvider.memberClasses.firstWhere(
          (c) => c.id == progress.classId,
          orElse: () => classProvider.teacherClasses.firstWhere(
            (c) => c.id == progress.classId,
          ),
        );

        return LearningPathSection(
          classId: progress.classId,
          lessonIds: classModel.lessonIds,
        );
      } catch (_) {
        return EmptyLearningPath(onPickLesson: _showPickLessonDialog);
      }
    }

    return EmptyLearningPath(onPickLesson: _showPickLessonDialog);
  }


  /// Navigate đến chế độ học tương ứng
  Future<void> _continueLearning() async {
    final userProvider = context.read<UserProvider>();
    final lessonProvider = context.read<LessonProvider>();
    final progress = userProvider.currentLearningProgress;

    if (progress == null) return;

    final lesson = await lessonProvider.getLessonById(progress.lessonId);
    if (lesson == null) {
      _showErrorSnackBar('Không tìm thấy bộ thẻ');
      return;
    }

    final cards = await lessonProvider.getCards(progress.lessonId);
    if (cards.isEmpty) {
      _showErrorSnackBar('Bộ thẻ không có thẻ nào');
      return;
    }

    _navigateToLearningMode(progress.mode, lesson, cards, progress.classId);
  }

  void _navigateToLearningMode(
    LearningMode mode,
    LessonModel lesson,
    List<CardModel> cards,
    String? classId,
  ) {
    switch (mode) {
      case LearningMode.flashcard:
        NavigationService.toFlashcardLearning(
          lesson: lesson,
          cards: cards,
          classId: classId,
        );
        break;
      case LearningMode.learn:
        NavigationService.toQuizLearning(
          lesson: lesson,
          cards: cards,
          classId: classId,
        );
        break;
      case LearningMode.test:
      case LearningMode.match:
      case LearningMode.game:
        final progress = context.read<UserProvider>().currentLearningProgress;
        NavigationService.toLearningModes(
          lesson,
          fromClass: progress?.belongsToClass ?? false,
          classId: classId,
        );
        break;
    }
  }

  /// Bắt đầu học bài ngẫu nhiên khi không có tiến độ
  Future<void> _startRandomLesson() async {
    final lessonProvider = context.read<LessonProvider>();
    final userLessons = lessonProvider.userLessons;

    if (userLessons.isEmpty) {
      _showWarningSnackBar('Bạn chưa có bộ thẻ nào');
      return;
    }

    final lesson = userLessons.first;
    NavigationService.toLearningModes(lesson);
  }

  /// Hiển thị dialog chọn Class và Lesson để đặt làm current learning
  Future<void> _showPickLessonDialog() async {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    final lessonProvider = context.read<LessonProvider>();
    final uid = authProvider.user?.uid;

    if (uid == null || uid.isEmpty) return;

    final result = await PickLessonDialog.show(context, userId: uid);

    if (result != null && mounted) {
      final classId = result['classId'] as String;
      final lesson = result['lesson'] as LessonModel;

      final cards = await lessonProvider.getCards(lesson.id);

      if (cards.isEmpty) {
        _showErrorSnackBar('Bộ thẻ không có thẻ nào');
        return;
      }

      await userProvider.saveCurrentLearningProgress(
        uid: uid,
        lessonId: lesson.id,
        lessonTitle: lesson.title,
        mode: LearningMode.flashcard,
        currentIndex: 0,
        totalCards: cards.length,
        classId: classId,
      );

      if (mounted) {
        _showSuccessSnackBar('Đã chọn "${lesson.title}" làm bài học hiện tại');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _showWarningSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.warning,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
      ),
    );
  }
}
