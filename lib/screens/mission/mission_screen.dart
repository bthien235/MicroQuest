import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/mission_model.dart';
import 'package:microquest/models/mission_with_progress_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/mission_provider.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/error_view.dart';
import 'package:microquest/widgets/buttons/primary_button.dart';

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

  Future<void> _completeMission(MissionWithProgressModel missionWithProgress) async {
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

          final missions = provider.userMissions;

          if (missions.isEmpty) {
            return _buildEmptyState();
          }

          // Phân loại missions
          final oneTimeMissions = missions
              .where((m) => m.mission.type == MissionType.oneTime)
              .toList();
          final dailyMissions = missions
              .where((m) => m.mission.type == MissionType.daily || m.mission.type == MissionType.event)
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có nhiệm vụ nào',
            style: AppTextStyles.body1.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hãy tham gia lớp học để nhận nhiệm vụ',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Text(
        title,
        style: AppTextStyles.heading3.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMissionCard(MissionWithProgressModel missionWithProgress) {
    final mission = missionWithProgress.mission;
    final progress = missionWithProgress.progress;
    final isCompleted = missionWithProgress.isCompletedOneTime;
    final canComplete = missionWithProgress.canComplete;

    // Tính progress percentage
    double? progressValue;
    String? progressText;
    if (progress != null && mission.requirementValue > 0) {
      progressValue = progress.progressValue / mission.requirementValue;
      progressText = '${progress.progressValue}/${mission.requirementValue}';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: isCompleted ? AppColors.success : AppColors.borderLight,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isCompleted
                  ? AppColors.success.withValues(alpha: 0.2)
                  : AppColors.secondaryBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: Icon(
              _getMissionIcon(mission.requirementType),
              color: isCompleted ? AppColors.success : AppColors.textPrimary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mission.title,
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '+${mission.xpReward} XP${mission.streakEligible ? ' • Tính streak' : ''}',
                  style: AppTextStyles.caption,
                ),
                if (progressValue != null && !isCompleted) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progressValue.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: AppColors.secondaryBackground,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Button hoặc Status
          if (isCompleted)
            Icon(Icons.check_circle, color: AppColors.success, size: 28)
          else if (canComplete)
            PrimaryButton(
              text: 'Hoàn thành',
              backgroundColor: AppColors.success,
              onPressed: () => _completeMission(missionWithProgress),
            )
          else if (progressText != null)
            Text(
              progressText,
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTipsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight, width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.lightbulb_outline, color: AppColors.warning, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Mẹo: Hoàn thành nhiệm vụ mỗi ngày để giữ chuỗi và nhận thêm XP.',
                style: AppTextStyles.caption,
              ),
            ),
          ],
        ),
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
