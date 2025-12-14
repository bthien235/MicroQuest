import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/models/enums/learning_mode.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/widgets/buttons/primary_button.dart';
import 'package:microquest/widgets/dialogs/pick_lesson_dialog.dart';
import 'package:microquest/widgets/home/learning_path_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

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
        // Chỉ fetch weekly streak data (từ learning_activities collection)
        // currentLearningProgress và lessonCompletions đã được realtime listener cập nhật
        userProvider.fetchWeeklyStreakData(uid);
      }
    });
  }

  /// Navigate đến chế độ học tương ứng
  Future<void> _continueLearning() async {
    final userProvider = context.read<UserProvider>();
    final lessonProvider = context.read<LessonProvider>();
    final progress = userProvider.currentLearningProgress;
    
    if (progress == null) return;

    // Lấy lesson và cards
    final lesson = await lessonProvider.getLessonById(progress.lessonId);
    if (lesson == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không tìm thấy bộ thẻ'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    final cards = await lessonProvider.getCards(progress.lessonId);
    if (cards.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bộ thẻ không có thẻ nào'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    // Navigate đến chế độ học tương ứng
    switch (progress.mode) {
      case LearningMode.flashcard:
        NavigationService.toFlashcardLearning(
          lesson: lesson,
          cards: cards,
          classId: progress.classId,
        );
        break;
      case LearningMode.learn:
        NavigationService.toQuizLearning(
          lesson: lesson,
          cards: cards,
          classId: progress.classId,
        );
        break;
      case LearningMode.test:
      case LearningMode.match:
      case LearningMode.game:
        // Các chế độ khác navigate đến LearningModesScreen
        NavigationService.toLearningModes(
          lesson,
          fromClass: progress.belongsToClass,
          classId: progress.classId,
        );
        break;
    }
  }

  /// Bắt đầu học bài ngẫu nhiên khi không có tiến độ
  Future<void> _startRandomLesson() async {
    final lessonProvider = context.read<LessonProvider>();
    final userLessons = lessonProvider.userLessons;
    
    if (userLessons.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bạn chưa có bộ thẻ nào'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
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

      // Lấy cards của lesson
      final cards = await lessonProvider.getCards(lesson.id);

      if (cards.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bộ thẻ không có thẻ nào'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      // Lưu current learning progress với mode flashcard, index 0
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã chọn "${lesson.title}" làm bài học hiện tại'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final lessonProvider = context.watch<LessonProvider>();
    // Ưu tiên dùng userProvider.user (realtime) nếu có, fallback về authProvider.user
    final user = userProvider.user ?? authProvider.user;
    final streakDays = userProvider.weeklyStreakData;
    return Container(
      color: AppColors.primaryBackground,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.home, color: Colors.white, size: 28),
                        SizedBox(width: 12),
                        Text(
                          'Trang chủ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E2749),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${user?.xp ?? 0} XP',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Greeting
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Xin chào!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(context, RouteNames.mission);
                      },
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSmall,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.purple.shade600,
                              Colors.purple.shade400,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusSmall,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.purple.withValues(alpha: 0.4),
                              blurRadius: 8,
                              spreadRadius: 0,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.stars_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Nhiệm vụ',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Streak Section với hiệu ứng lửa đẹp
              Builder(
                builder: (context) {
                  // Kiểm tra hôm nay đã thắp chuỗi chưa
                  final todayIndex = DateTime.now().weekday - 1; // 0 = T2, 6 = CN
                  final hasBurnedToday = streakDays.isNotEmpty && 
                      todayIndex >= 0 && 
                      todayIndex < streakDays.length && 
                      streakDays[todayIndex];
                  
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                        border: Border.all(color: AppColors.borderLight, width: 1),
                      ),
                      child: Column(
                        children: [
                          // Header với lửa và số streak tách riêng
                          Row(
                            children: [
                              // Icon lửa với hiệu ứng glow (chỉ sáng khi đã thắp hôm nay)
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: hasBurnedToday
                                      ? RadialGradient(
                                          colors: [
                                            Colors.orange.withValues(alpha: 0.3),
                                            Colors.transparent,
                                          ],
                                          radius: 0.8,
                                        )
                                      : null,
                                  color: hasBurnedToday ? null : const Color(0xFF2D3748),
                                  boxShadow: hasBurnedToday
                                      ? [
                                          BoxShadow(
                                            color: Colors.orange.withValues(alpha: 0.4),
                                            blurRadius: 16,
                                            spreadRadius: 2,
                                          ),
                                          BoxShadow(
                                            color: Colors.red.withValues(alpha: 0.2),
                                            blurRadius: 24,
                                            spreadRadius: 4,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: hasBurnedToday
                                    ? ShaderMask(
                                        shaderCallback: (bounds) => const LinearGradient(
                                          colors: [
                                            Color(0xFFFF6B35),
                                            Color(0xFFFF8C42),
                                            Color(0xFFFFD93D),
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          stops: [0.0, 0.5, 1.0],
                                        ).createShader(bounds),
                                        child: const Icon(
                                          Icons.local_fire_department,
                                          size: 44,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        Icons.local_fire_department,
                                        size: 44,
                                        color: Colors.grey.shade600,
                                      ),
                              ),
                          const SizedBox(width: 16),
                          // Số streak và thông tin
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      '${user?.streak ?? 0}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        height: 1,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'ngày streak',
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),

                              ],
                            ),
                          ),
                          // Nút xem lịch streak
                          InkWell(
                            onTap: () => _showStreakCalendarDialog(context, userProvider),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.visibility_outlined,
                                color: Colors.grey.shade500,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Các ngày trong tuần với icon lửa
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(7, (index) {
                          final isActive = streakDays[index];
                          return Column(
                            children: [
                              // Ô ngày với icon lửa khi active
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isActive
                                      ? null
                                      : const Color(0xFF2D3748),
                                  gradient: isActive
                                      ? const RadialGradient(
                                          colors: [
                                            Color(0xFFFF8C42),
                                            Color(0xFFFF6B35),
                                          ],
                                          radius: 0.85,
                                        )
                                      : null,
                                  boxShadow: isActive
                                      ? [
                                          BoxShadow(
                                            color: Colors.orange.withValues(alpha: 0.5),
                                            blurRadius: 10,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: isActive
                                    ? ShaderMask(
                                        shaderCallback: (bounds) =>
                                            const LinearGradient(
                                          colors: [
                                            Color(0xFFFFD93D),
                                            Colors.white,
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ).createShader(bounds),
                                        child: const Icon(
                                          Icons.local_fire_department,
                                          size: 22,
                                          color: Colors.white,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                dayLabels[index],
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.orange.shade300
                                      : Colors.grey.shade600,
                                  fontSize: 11,
                                  fontWeight: isActive
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Current Lesson Card
              _buildCurrentLessonCard(userProvider, lessonProvider),

              const SizedBox(height: 24),

              // Learning Path Section - hiển thị lessons theo classId từ currentLearningProgress
              _buildLearningPathSection(userProvider),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// Build Learning Path Section dựa trên currentLearningProgress
  Widget _buildLearningPathSection(UserProvider userProvider) {
    final progress = userProvider.currentLearningProgress;
    final classProvider = context.watch<ClassProvider>();

    // Nếu có classId từ currentLearningProgress, hiển thị lessons của class đó
    if (progress != null && progress.classId != null && progress.classId!.isNotEmpty) {
      // Tìm class để lấy lessonIds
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
        // Class không tìm thấy, hiển thị empty state
        return _buildEmptyLearningPath();
      }
    }

    // Nếu không có classId, hiển thị empty state hoặc gợi ý chọn class
    return _buildEmptyLearningPath();
  }

  /// Empty state khi chưa có class được chọn
  Widget _buildEmptyLearningPath() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight, width: 1),
        ),
        child: Column(
          children: [
            Icon(
              Icons.school_outlined,
              color: Colors.grey.shade500,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Lộ trình học',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Chọn một bài học từ lớp để xem lộ trình học tập',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _showPickLessonDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Chọn bài học'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStreakCalendarDialog(BuildContext context, UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (context) => _StreakCalendarDialog(userProvider: userProvider),
    );
  }

  /// Build Current Lesson Card widget
  Widget _buildCurrentLessonCard(UserProvider userProvider, LessonProvider lessonProvider) {
    final progress = userProvider.currentLearningProgress;

    // Lấy thông tin hiển thị
    String title;
    String subtitle;
    double progressValue;
    bool hasProgress = progress != null;

    if (hasProgress) {
      // Có tiến độ học tập hiện tại
      title = 'Chủ đề: ${progress.lessonTitle}';
      subtitle = '${progress.mode.displayName} • ${progress.currentIndex}/${progress.totalCards}';
      progressValue = progress.progressPercent;
    } else {
      // Không có tiến độ, lấy bài học bất kỳ của user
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.book, color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progressValue,
                minHeight: 8,
                backgroundColor: const Color(0xFF2D3748),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: 'Tiếp tục',
                    icon: Icons.play_arrow,
                    backgroundColor: AppColors.success,
                    onPressed: hasProgress ? _continueLearning : _startRandomLesson,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBackground,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  child: IconButton(
                    onPressed: _showPickLessonDialog,
                    icon: const Icon(
                      Icons.change_circle_outlined,
                      color: Colors.white,
                    ),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}

/// Dialog hiển thị lịch streak với khả năng chọn tháng/năm
class _StreakCalendarDialog extends StatefulWidget {
  final UserProvider userProvider;

  const _StreakCalendarDialog({required this.userProvider});

  @override
  State<_StreakCalendarDialog> createState() => _StreakCalendarDialogState();
}

class _StreakCalendarDialogState extends State<_StreakCalendarDialog> {
  late int _selectedYear;
  late int _selectedMonth;
  List<DateTime> _streakDates = [];
  bool _isLoading = false;

  final List<String> _monthNames = [
    'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4',
    'Tháng 5', 'Tháng 6', 'Tháng 7', 'Tháng 8',
    'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
    _streakDates = widget.userProvider.streakDates;
  }

  Future<void> _loadStreakDates() async {
    setState(() => _isLoading = true);
    
    final authProvider = context.read<AuthProvider>();
    final uid = authProvider.user?.uid;
    
    if (uid != null && uid.isNotEmpty) {
      final dates = await widget.userProvider.fetchStreakDatesForMonth(
        uid, _selectedYear, _selectedMonth,
      );
      setState(() {
        _streakDates = dates;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _previousMonth() {
    setState(() {
      if (_selectedMonth == 1) {
        _selectedMonth = 12;
        _selectedYear--;
      } else {
        _selectedMonth--;
      }
    });
    _loadStreakDates();
  }

  void _nextMonth() {
    final now = DateTime.now();
    // Không cho phép chọn tháng trong tương lai
    if (_selectedYear > now.year || 
        (_selectedYear == now.year && _selectedMonth >= now.month)) {
      return;
    }
    
    setState(() {
      if (_selectedMonth == 12) {
        _selectedMonth = 1;
        _selectedYear++;
      } else {
        _selectedMonth++;
      }
    });
    _loadStreakDates();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final canGoNext = !(_selectedYear > now.year || 
        (_selectedYear == now.year && _selectedMonth >= now.month));

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFFFD93D)],
                      ).createShader(bounds),
                      child: const Icon(
                        Icons.local_fire_department,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Lịch Streak',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Month/Year selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: Icon(
                    Icons.chevron_left,
                    color: Colors.grey.shade400,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _showMonthYearPicker(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D3748),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_monthNames[_selectedMonth - 1]} $_selectedYear',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: canGoNext ? _nextMonth : null,
                  icon: Icon(
                    Icons.chevron_right,
                    color: canGoNext ? Colors.grey.shade400 : Colors.grey.shade700,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Calendar grid với header
            _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : _buildCalendarGrid(),
          ],
        ),
      ),
    );
  }

  void _showMonthYearPicker() {
    final now = DateTime.now();
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Chọn tháng/năm',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  // Month picker
                  Expanded(
                    child: ListWheelScrollView.useDelegate(
                      itemExtent: 40,
                      controller: FixedExtentScrollController(
                        initialItem: _selectedMonth - 1,
                      ),
                      onSelectedItemChanged: (index) {
                        setState(() => _selectedMonth = index + 1);
                      },
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: 12,
                        builder: (context, index) {
                          final isDisabled = _selectedYear == now.year && index + 1 > now.month;
                          return Center(
                            child: Text(
                              _monthNames[index],
                              style: TextStyle(
                                color: isDisabled ? Colors.grey.shade700 : Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Year picker
                  Expanded(
                    child: ListWheelScrollView.useDelegate(
                      itemExtent: 40,
                      controller: FixedExtentScrollController(
                        initialItem: now.year - _selectedYear + 5,
                      ),
                      onSelectedItemChanged: (index) {
                        setState(() => _selectedYear = now.year - index + 5);
                      },
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: 10,
                        builder: (context, index) {
                          final year = now.year - index + 5;
                          final isDisabled = year > now.year;
                          return Center(
                            child: Text(
                              '$year',
                              style: TextStyle(
                                color: isDisabled ? Colors.grey.shade700 : Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _loadStreakDates();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Xác nhận',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDayOfMonth = DateTime(_selectedYear, _selectedMonth, 1);
    final lastDayOfMonth = DateTime(_selectedYear, _selectedMonth + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final startWeekday = firstDayOfMonth.weekday; // 1 = Monday, 7 = Sunday
    final now = DateTime.now();

    // Tính số tuần cần hiển thị
    final totalCells = (startWeekday - 1) + daysInMonth;
    final numRows = (totalCells / 7).ceil() + 1; // +1 cho header

    return Table(
      defaultColumnWidth: const FixedColumnWidth(38),
      children: List.generate(numRows, (rowIndex) {
        if (rowIndex == 0) {
          // Header row
          return TableRow(
            children: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']
                .map((day) => Container(
                      height: 32,
                      alignment: Alignment.center,
                      child: Text(
                        day,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ))
                .toList(),
          );
        }

        // Data rows
        return TableRow(
          children: List.generate(7, (colIndex) {
            final cellIndex = (rowIndex - 1) * 7 + colIndex;
            final dayNumber = cellIndex - (startWeekday - 2);

            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox(height: 38);
            }

            final date = DateTime(_selectedYear, _selectedMonth, dayNumber);
            final hasStreak = _streakDates.any((d) =>
                d.year == date.year &&
                d.month == date.month &&
                d.day == date.day);
            final isToday = date.year == now.year &&
                date.month == now.month &&
                date.day == now.day;

            return Container(
              height: 38,
              alignment: Alignment.center,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasStreak
                      ? null
                      : (isToday ? const Color(0xFF2D3748) : null),
                  gradient: hasStreak
                      ? const RadialGradient(
                          colors: [Color(0xFFFF8C42), Color(0xFFFF6B35)],
                          radius: 0.85,
                        )
                      : null,
                  border: isToday && !hasStreak
                      ? Border.all(color: Colors.orange.shade400, width: 1.5)
                      : null,
                  boxShadow: hasStreak
                      ? [
                          BoxShadow(
                            color: Colors.orange.withValues(alpha: 0.4),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: hasStreak
                      ? const Icon(
                          Icons.local_fire_department,
                          color: Colors.white,
                          size: 16,
                        )
                      : Text(
                          '$dayNumber',
                          style: TextStyle(
                            color: isToday
                                ? Colors.orange.shade400
                                : Colors.grey.shade600,
                            fontSize: 12,
                            fontWeight:
                                isToday ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}
