import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/mission_model.dart';
import 'package:microquest/models/mission_with_progress_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/mission_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/error_view.dart';

class MissionScreen extends StatefulWidget {
  const MissionScreen({super.key});

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  @override
  void initState() {
    super.initState();
    // Load missions sau khi build xong để tránh setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMissions();
    });
  }

  Future<void> _loadMissions() async {
    final authProvider = context.read<AuthProvider>();
    final classProvider = context.read<ClassProvider>();
    final missionProvider = context.read<MissionProvider>();

    final uid = authProvider.user?.uid;
    if (uid == null) return;

    // Lấy danh sách classIds của user
    final userClassIds = classProvider.classes.map((c) => c.id).toList();

    await missionProvider.loadUserMissions(uid, userClassIds);
  }

  Future<void> _completeMission(
    MissionWithProgressModel missionWithProgress,
  ) async {
    final authProvider = context.read<AuthProvider>();
    final missionProvider = context.read<MissionProvider>();

    final uid = authProvider.user?.uid;
    if (uid == null) return;

    final success = await missionProvider.completeMission(
      uid,
      missionWithProgress.mission,
    );

    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Hoàn thành nhiệm vụ! +${missionWithProgress.mission.xpReward} XP',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  /// Navigate đến Library tab để hoàn thành nhiệm vụ
  void _goToLibrary() {
    // Pop về MainScreen và chuyển đến Library tab (index = 1)
    Navigator.of(context).pushNamedAndRemoveUntil(
      RouteNames.home,
      (route) => false,
      arguments: {'initialTabIndex': 1},
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Nhiệm vụ',
      showBackButton: true,
      body: Consumer<MissionProvider>(
        builder: (context, provider, child) {
          if (provider.userMissionsState.isLoading) {
            return const LoadingIndicator();
          }

          if (provider.userMissionsState.isError) {
            return ErrorView(
              message: provider.errorMessage ?? 'Có lỗi xảy ra',
              onRetry: _loadMissions,
            );
          }

          // Filter missions: ẩn one_time đã hoàn thành
          final missions = provider.userMissions
              .where((m) => m.shouldDisplay)
              .toList();

          if (missions.isEmpty) {
            return _buildEmptyState();
          }

          // Phân loại missions
          final oneTimeMissions = missions
              .where((m) => m.mission.type == MissionType.oneTime)
              .toList();
          final dailyMissions = missions
              .where((m) => m.mission.type == MissionType.daily)
              .toList();
          final eventMissions = missions
              .where((m) => m.mission.type == MissionType.event)
              .toList();

          return RefreshIndicator(
            onRefresh: _loadMissions,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nhiệm vụ một lần
                  if (oneTimeMissions.isNotEmpty) ...[
                    _buildSectionTitle('Nhiệm vụ một lần'),
                    ...oneTimeMissions.map((m) => _buildMissionCard(m)),
                  ],

                  // Nhiệm vụ hàng ngày
                  if (dailyMissions.isNotEmpty) ...[
                    _buildSectionTitle('Nhiệm vụ hàng ngày'),
                    ...dailyMissions.map((m) => _buildMissionCard(m)),
                  ],

                  // Nhiệm vụ sự kiện (tiến hóa)
                  if (eventMissions.isNotEmpty) ...[
                    _buildSectionTitle('Nhiệm vụ sự kiện'),
                    ...eventMissions.map((m) => _buildMissionCard(m)),
                  ],

                  const SizedBox(height: 16),

                  // Tips
                  _buildTipsCard(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 64,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Chưa có nhiệm vụ nào',
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy tham gia lớp học để nhận nhiệm vụ\nvà kiếm thêm XP!',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _goToLibrary,
              icon: const Icon(Icons.school_outlined),
              label: const Text('Khám phá lớp học'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Text(
        title,
        style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMissionCard(MissionWithProgressModel missionWithProgress) {
    final mission = missionWithProgress.mission;
    final progress = missionWithProgress.progress;
    final isCompleted =
        missionWithProgress.isCompletedOneTime ||
        (mission.type == MissionType.daily &&
            missionWithProgress.isCompletedToday);
    final canComplete = missionWithProgress.canComplete;

    // Tính progress percentage và text
    double progressValue = 0.0;
    String progressText = '0/${mission.requirementValue}';

    if (mission.type == MissionType.event) {
      final nextMilestone = missionWithProgress.nextEventMilestone;
      final currentProgress = progress?.progressValue ?? 0;
      progressValue = nextMilestone > 0 ? currentProgress / nextMilestone : 0.0;
      progressText = '$currentProgress/$nextMilestone';
    } else if (mission.requirementValue > 0) {
      final currentProgress = progress?.progressValue ?? 0;
      progressValue = currentProgress / mission.requirementValue;
      progressText = '$currentProgress/${mission.requirementValue}';
    }

    // XP reward
    final xpReward = missionWithProgress.currentXpReward;

    // Màu sắc theo trạng thái và loại mission
    final typeColor = _getMissionTypeColor(mission.type);
    final cardColor = isCompleted
        ? AppColors.success.withValues(alpha: 0.1)
        : canComplete
            ? AppColors.warning.withValues(alpha: 0.08)
            : AppColors.cardBackground;
    final borderColor = isCompleted
        ? AppColors.success.withValues(alpha: 0.5)
        : canComplete
            ? AppColors.warning.withValues(alpha: 0.5)
            : AppColors.borderLight;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Icon + Title + Action
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getMissionIcon(mission.requirementType),
                  color: typeColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              // Title + Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.title,
                      style: AppTextStyles.body2.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration:
                            isCompleted ? TextDecoration.lineThrough : null,
                        color: isCompleted
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (mission.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        mission.description,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Action button hoặc icon tích
              if (!isCompleted)
                canComplete
                    ? SizedBox(
                        height: 28,
                        child: ElevatedButton(
                          onPressed: () => _completeMission(missionWithProgress),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: AppColors.textPrimary,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Nhận'),
                        ),
                      )
                    : SizedBox(
                        height: 28,
                        child: OutlinedButton(
                          onPressed: _goToLibrary,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: typeColor,
                            side: BorderSide(color: typeColor, width: 1),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Học'),
                        ),
                      )
              else
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: AppColors.success,
                    size: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Row 2: Tags (loại mission, XP, streak, số lần)
          Row(
            children: [
              // Loại mission tag
              _buildMiniTag(
                icon: _getMissionTypeIcon(mission.type),
                text: mission.type.displayName,
                color: typeColor,
              ),
              const SizedBox(width: 6),
              // XP tag
              _buildMiniTag(
                icon: Icons.star_rounded,
                text: '+$xpReward XP',
                color: AppColors.warning,
              ),
              // Streak tag
              if (mission.streakEligible) ...[
                const SizedBox(width: 6),
                _buildMiniTag(
                  icon: Icons.local_fire_department,
                  text: 'Streak',
                  color: Colors.deepOrange,
                ),
              ],
              // Số lần hoàn thành (event)
              if (mission.type == MissionType.event) ...[
                const SizedBox(width: 6),
                _buildMiniTag(
                  icon: Icons.repeat,
                  text: 'Lần ${missionWithProgress.completedCount + 1}',
                  color: AppColors.info,
                ),
              ],
            ],
          ),
          // Row 3: Progress bar (nếu chưa hoàn thành)
          if (!isCompleted) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Tiến độ',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: progressValue.clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor:
                          AppColors.secondaryBackground.withValues(alpha: 0.5),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        canComplete ? AppColors.success : typeColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  progressText,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniTag({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getMissionTypeIcon(MissionType type) {
    switch (type) {
      case MissionType.daily:
        return Icons.today;
      case MissionType.oneTime:
        return Icons.flag;
      case MissionType.event:
        return Icons.emoji_events;
    }
  }

  Color _getMissionTypeColor(MissionType type) {
    switch (type) {
      case MissionType.daily:
        return AppColors.info;
      case MissionType.oneTime:
        return AppColors.success;
      case MissionType.event:
        return Colors.purple;
    }
  }

  Widget _buildTipsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warning.withValues(alpha: 0.15),
            AppColors.warning.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: AppColors.warning,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mẹo hay',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Hoàn thành nhiệm vụ mỗi ngày để giữ chuỗi streak và nhận thêm XP!',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getMissionIcon(String requirementType) {
    switch (requirementType) {
      case 'complete_lesson':
        return Icons.school;
      case 'study_time':
        return Icons.timer;
      case 'streak':
        return Icons.local_fire_department;
      case 'xp':
        return Icons.track_changes;
      case 'flashcard':
        return Icons.style;
      case 'quiz':
        return Icons.quiz;
      default:
        return Icons.assignment;
    }
  }
}
