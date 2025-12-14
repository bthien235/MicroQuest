import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/test_room_model.dart';
import '../../models/enums/learning_mode.dart';
import '../../providers/auth_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/mission_provider.dart';
import '../../providers/test_room_provider.dart';
import '../../widgets/common/app_scaffold.dart';
import '../../routes/navigation_service.dart';

/// Màn hình kết quả kiểm tra
class TestResultScreen extends StatefulWidget {
  final int correctCount;
  final int totalCount;
  final int score;
  final bool isMultiplayer;
  final String? lessonId;

  const TestResultScreen({
    super.key,
    required this.correctCount,
    required this.totalCount,
    required this.score,
    this.isMultiplayer = false,
    this.lessonId,
  });

  @override
  State<TestResultScreen> createState() => _TestResultScreenState();
}

class _TestResultScreenState extends State<TestResultScreen> {
  bool _hasTracked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trackLearningCompletion();
    });
  }

  Future<void> _trackLearningCompletion() async {
    if (_hasTracked) return;
    _hasTracked = true;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final classProvider = Provider.of<ClassProvider>(context, listen: false);
      final missionProvider = Provider.of<MissionProvider>(
        context,
        listen: false,
      );

      final uid = authProvider.user?.uid;
      if (uid == null) return;

      final userClassIds = classProvider.classes.map((c) => c.id).toList();

      final result = await missionProvider.recordLearningCompletion(
        uid: uid,
        mode: LearningMode.test,
        userClassIds: userClassIds,
        lessonId: widget.lessonId,
      );

      if (result != null && result.hasCompletedMissions && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Hoàn thành ${result.completedMissions.length} nhiệm vụ! +${result.totalXpEarned} XP',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      // Ignore tracking errors
    }
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (widget.correctCount / widget.totalCount * 100).round();
    final isPassed = percentage >= 60;

    return AppScaffold(
      title: 'Kết quả',
      showBackButton: false,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            children: [
              const SizedBox(height: AppDimensions.spaceLarge),
              _buildResultIcon(isPassed),
              const SizedBox(height: AppDimensions.spaceLarge),
              Text(
                isPassed ? 'Xuất sắc!' : 'Cố gắng hơn nhé!',
                style: AppTextStyles.heading1,
              ),
              const SizedBox(height: AppDimensions.spaceDefault),
              _buildScoreCard(percentage),
              const SizedBox(height: AppDimensions.spaceLarge),
              _buildStatsRow(),
              if (widget.isMultiplayer) ...[
                const SizedBox(height: AppDimensions.spaceLarge),
                _buildLeaderboard(context),
              ],
              const SizedBox(height: AppDimensions.spaceXLarge),
              _buildButtons(context),
              const SizedBox(height: AppDimensions.spaceLarge),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultIcon(bool isPassed) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: (isPassed ? AppColors.success : AppColors.warning).withValues(
          alpha: 0.2,
        ),
      ),
      child: Icon(
        isPassed ? Icons.emoji_events : Icons.sentiment_neutral,
        size: 60,
        color: isPassed ? AppColors.success : AppColors.warning,
      ),
    );
  }

  Widget _buildScoreCard(int percentage) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Column(
        children: [
          Text(
            '$percentage%',
            style: AppTextStyles.heading1.copyWith(
              fontSize: 48,
              color: percentage >= 60 ? AppColors.success : AppColors.warning,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSmall),
          Text(
            'Điểm số: ${widget.score}',
            style: AppTextStyles.heading3.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(
          icon: Icons.check_circle,
          value: '${widget.correctCount}',
          label: 'Đúng',
          color: AppColors.success,
        ),
        _buildStatItem(
          icon: Icons.cancel,
          value: '${widget.totalCount - widget.correctCount}',
          label: 'Sai',
          color: AppColors.error,
        ),
        _buildStatItem(
          icon: Icons.quiz,
          value: '${widget.totalCount}',
          label: 'Tổng',
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: AppDimensions.iconLarge),
        const SizedBox(height: AppDimensions.spaceSmall),
        Text(value, style: AppTextStyles.heading2),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _buildLeaderboard(BuildContext context) {
    final currentUserId = context.read<AuthProvider>().user?.uid;

    return Consumer<TestRoomProvider>(
      builder: (context, provider, _) {
        final participants = provider.participants;
        if (participants.isEmpty) return const SizedBox.shrink();

        // Sort by score
        final sorted = List<TestParticipant>.from(participants)
          ..sort((a, b) => b.score.compareTo(a.score));

        return Container(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bảng xếp hạng', style: AppTextStyles.heading3),
              const SizedBox(height: AppDimensions.spaceDefault),
              ...sorted.take(5).toList().asMap().entries.map((entry) {
                final index = entry.key;
                final p = entry.value;
                final isCurrentUser = p.userId == currentUserId;
                return Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppDimensions.paddingSmall,
                  ),
                  child: Row(
                    children: [
                      _buildRankBadge(index + 1),
                      const SizedBox(width: AppDimensions.spaceDefault),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: p.displayName,
                                style: AppTextStyles.body1,
                              ),
                              if (isCurrentUser)
                                TextSpan(
                                  text: ' (bạn)',
                                  style: AppTextStyles.body2.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        '${p.score}',
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRankBadge(int rank) {
    Color color;
    switch (rank) {
      case 1:
        color = AppColors.rankGold;
        break;
      case 2:
        color = AppColors.rankSilver;
        break;
      case 3:
        color = AppColors.rankBronze;
        break;
      default:
        color = AppColors.textSecondary;
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$rank',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (widget.isMultiplayer) {
                context.read<TestRoomProvider>().clearState();
              }
              NavigationService.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.paddingMedium,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
            ),
            child: const Text('Hoàn thành', style: AppTextStyles.button),
          ),
        ),
      ],
    );
  }
}
