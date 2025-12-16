import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/lesson_completion_model.dart';
import 'package:microquest/models/enums/learning_mode.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/routes/navigation_service.dart';

/// Widget hiển thị Learning Path Section với 3 tab:
/// - Đang học: lessons chưa hoàn thành
/// - Đã học: lessons đã hoàn thành
/// - Tất cả: tất cả lessons trong class
class LearningPathSection extends StatefulWidget {
  final String? classId;
  final List<String> lessonIds;

  const LearningPathSection({
    super.key,
    this.classId,
    required this.lessonIds,
  });

  @override
  State<LearningPathSection> createState() => _LearningPathSectionState();
}

class _LearningPathSectionState extends State<LearningPathSection>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<LessonModel> _lessons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadLessons();
  }

  @override
  void didUpdateWidget(LearningPathSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.classId != widget.classId ||
        oldWidget.lessonIds.length != widget.lessonIds.length) {
      _loadLessons();
    }
  }

  /// Load lessons data
  Future<void> _loadLessons() async {
    if (widget.lessonIds.isEmpty) {
      setState(() {
        _lessons = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    final lessonProvider = context.read<LessonProvider>();

    // Load lessons
    final lessons = await lessonProvider.getLessonsByIds(widget.lessonIds);

    if (mounted) {
      setState(() {
        _lessons = lessons;
        _isLoading = false;
      });
    }
  }

  /// Lấy danh sách lessons đang học (chưa hoàn thành)
  List<LessonModel> _getInProgressLessons(List<LessonCompletionModel> completions) {
    final completedIds = completions
        .where((c) => c.isCompleted)
        .map((c) => c.lessonId)
        .toSet();
    return _lessons.where((l) => !completedIds.contains(l.id)).toList();
  }

  /// Lấy danh sách lessons đã học (đã hoàn thành)
  List<LessonModel> _getCompletedLessons(List<LessonCompletionModel> completions) {
    final completedIds = completions
        .where((c) => c.isCompleted)
        .map((c) => c.lessonId)
        .toSet();
    return _lessons.where((l) => completedIds.contains(l.id)).toList();
  }

  /// Lấy completion info cho lesson
  LessonCompletionModel? _getCompletion(String lessonId, List<LessonCompletionModel> completions) {
    try {
      return completions.firstWhere((c) => c.lessonId == lessonId);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Lắng nghe thay đổi từ UserProvider
    final userProvider = context.watch<UserProvider>();
    final completions = userProvider.lessonCompletions;
    
    final inProgressLessons = _getInProgressLessons(completions);
    final completedLessons = _getCompletedLessons(completions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Lộ trình học',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // TabBar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: AppColors.borderLight, width: 1),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade600, Colors.blue.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.4),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey.shade500,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.normal,
              ),
              tabs: const [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_circle, size: 16),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Đang học',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 16),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Đã học',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.list, size: 16),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Tất cả',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // TabBarView
        SizedBox(
          height: 280,
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildLessonList(inProgressLessons, completions, showProgress: true),
                    _buildLessonList(completedLessons, completions, showCompleted: true),
                    _buildLessonList(_lessons, completions, showAll: true),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildLessonList(
    List<LessonModel> lessons,
    List<LessonCompletionModel> completions, {
    bool showProgress = false,
    bool showCompleted = false,
    bool showAll = false,
  }) {
    if (lessons.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showProgress
                  ? Icons.school_outlined
                  : showCompleted
                      ? Icons.emoji_events_outlined
                      : Icons.folder_open_outlined,
              color: Colors.grey.shade600,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              showProgress
                  ? 'Chưa có bài học nào đang học'
                  : showCompleted
                      ? 'Chưa hoàn thành bài học nào'
                      : 'Chưa có bài học nào',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: lessons.length,
      itemBuilder: (context, index) {
        final lesson = lessons[index];
        final completion = _getCompletion(lesson.id, completions);
        final isCompleted = completion?.isCompleted ?? false;

        return _LessonCard(
          lesson: lesson,
          completion: completion,
          isCompleted: isCompleted,
          classId: widget.classId,
          onTap: () => _onLessonTap(lesson),
        );
      },
    );
  }

  void _onLessonTap(LessonModel lesson) {
    NavigationService.toLearningModes(
      lesson,
      fromClass: widget.classId != null,
      classId: widget.classId,
    );
  }
}

/// Card hiển thị thông tin lesson
class _LessonCard extends StatelessWidget {
  final LessonModel lesson;
  final LessonCompletionModel? completion;
  final bool isCompleted;
  final String? classId;
  final VoidCallback onTap;

  const _LessonCard({
    required this.lesson,
    this.completion,
    required this.isCompleted,
    this.classId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = _buildSubtitle();
    final progress = completion != null ? completion!.score / 100 : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isCompleted
                ? AppColors.success.withValues(alpha: 0.5)
                : AppColors.borderLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.success.withValues(alpha: 0.2)
                    : AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.play_circle_outline,
                color: isCompleted ? AppColors.success : AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                  ),
                  if (!isCompleted && completion != null) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: const Color(0xFF2D3748),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress >= 1.0 ? AppColors.success : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Trailing
            if (isCompleted)
              const Icon(Icons.star, color: Colors.amber, size: 20)
            else if (completion != null)
              Text(
                '${completion!.score}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey.shade600,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  String _buildSubtitle() {
    if (isCompleted) {
      return 'Hoàn thành • ${completion!.mode.displayName}';
    } else if (completion != null) {
      return '${completion!.mode.displayName} • ${completion!.score}%';
    } else {
      return '${lesson.totalCards} thẻ • Chưa học';
    }
  }
}
