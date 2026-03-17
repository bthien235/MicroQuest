import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/match_room_model.dart';
import '../../models/enums/learning_mode.dart';
import '../../providers/match_room_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/mission_provider.dart';
import '../../widgets/common/app_scaffold.dart';
import '../../routes/navigation_service.dart';

/// Màn hình kết quả game ghép thẻ
class MatchResultScreen extends StatefulWidget {
  final int score;
  final int matchedPairs;
  final int totalPairs;
  final int timeUsed;
  final bool isMultiplayer;
  final String? lessonId;

  const MatchResultScreen({
    super.key,
    required this.score,
    required this.matchedPairs,
    required this.totalPairs,
    required this.timeUsed,
    this.isMultiplayer = false,
    this.lessonId,
  });

  @override
  State<MatchResultScreen> createState() => _MatchResultScreenState();
}

class _MatchResultScreenState extends State<MatchResultScreen> {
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
        mode: LearningMode.match,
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
    final percentage = (widget.matchedPairs / widget.totalPairs * 100).round();

    return AppScaffold(
      title: 'Kết quả',
      showBackButton: false,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          children: [
            const SizedBox(height: AppDimensions.spaceLarge),
            _buildTrophyIcon(percentage),
            const SizedBox(height: AppDimensions.spaceLarge),
            _buildResultMessage(percentage),
            const SizedBox(height: AppDimensions.spaceXLarge),
            _buildScoreCard(),
            const SizedBox(height: AppDimensions.spaceDefault),
            _buildStatsCard(),
            if (widget.isMultiplayer) ...[
              const SizedBox(height: AppDimensions.spaceDefault),
              _buildLeaderboard(context),
            ],
            const SizedBox(height: AppDimensions.spaceXLarge),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTrophyIcon(int percentage) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getResultColor(percentage).withValues(alpha: 0.8),
            _getResultColor(percentage),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _getResultColor(percentage).withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Icon(
        _getResultIcon(percentage),
        size: 60,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildResultMessage(int percentage) {
    return Column(
      children: [
        Text(
          _getResultTitle(percentage),
          style: AppTextStyles.heading1.copyWith(
            color: _getResultColor(percentage),
          ),
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        Text(
          _getResultSubtitle(percentage),
          style: AppTextStyles.body2,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildScoreCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.info.withValues(alpha: 0.2),
            AppColors.info.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Text('Điểm số', style: AppTextStyles.body2),
          const SizedBox(height: AppDimensions.spaceSmall),
          Text(
            '${widget.score}',
            style: AppTextStyles.heading1.copyWith(
              fontSize: 48,
              color: AppColors.info,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.check_circle,
            value: '${widget.matchedPairs}/${widget.totalPairs}',
            label: 'Cặp ghép đúng',
            color: AppColors.success,
          ),
          Container(width: 1, height: 50, color: AppColors.borderLight),
          _buildStatItem(
            icon: Icons.timer,
            value: _formatTime(widget.timeUsed),
            label: 'Thời gian',
            color: AppColors.warning,
          ),
        ],
      ),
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
        Text(value, style: AppTextStyles.heading3.copyWith(color: color)),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _buildLeaderboard(BuildContext context) {
    return Consumer<MatchRoomProvider>(
      builder: (context, provider, _) {
        final participants = provider.participants;
        if (participants.isEmpty) return const SizedBox.shrink();

        // Sort by score
        final sorted = List<MatchParticipant>.from(participants)
          ..sort((a, b) => b.score.compareTo(a.score));

        return Container(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bảng xếp hạng', style: AppTextStyles.heading3),
              const SizedBox(height: AppDimensions.spaceDefault),
              ...sorted.asMap().entries.map((entry) {
                final index = entry.key;
                final participant = entry.value;
                return _buildLeaderboardItem(index + 1, participant);
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLeaderboardItem(int rank, MatchParticipant participant) {
    Color rankColor;
    IconData? rankIcon;

    switch (rank) {
      case 1:
        rankColor = const Color(0xFFFFD700); // Gold
        rankIcon = Icons.emoji_events;
        break;
      case 2:
        rankColor = const Color(0xFFC0C0C0); // Silver
        rankIcon = Icons.emoji_events;
        break;
      case 3:
        rankColor = const Color(0xFFCD7F32); // Bronze
        rankIcon = Icons.emoji_events;
        break;
      default:
        rankColor = AppColors.textSecondary;
        rankIcon = null;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: rank <= 3
            ? rankColor.withValues(alpha: 0.1)
            : AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: rank <= 3
            ? Border.all(color: rankColor.withValues(alpha: 0.3))
            : null,
      ),
      child: Row(
        children: [
          if (rankIcon != null)
            Icon(rankIcon, color: rankColor, size: 24)
          else
            SizedBox(
              width: 24,
              child: Text(
                '$rank',
                style: AppTextStyles.body1.copyWith(color: rankColor),
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(width: AppDimensions.spaceDefault),
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.info,
            backgroundImage: participant.avatarUrl != null
                ? NetworkImage(participant.avatarUrl!)
                : null,
            child: participant.avatarUrl == null
                ? Text(
                    participant.displayName[0].toUpperCase(),
                    style: const TextStyle(fontSize: 12),
                  )
                : null,
          ),
          const SizedBox(width: AppDimensions.spaceSmall),
          Expanded(
            child: Text(participant.displayName, style: AppTextStyles.body1),
          ),
          Text(
            '${participant.score}',
            style: AppTextStyles.heading3.copyWith(color: rankColor),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _onComplete(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.info,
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

  void _onComplete(BuildContext context) {
    if (widget.isMultiplayer) {
      // Multiplayer: quay lại MatchRoomScreen
      context.read<MatchRoomProvider>().clearState();
    }
    // Do MatchGameScreen dùng pushReplacement sang MatchResultScreen
    // nên chỉ cần pop 1 lần để về màn hình trước đó
    // - Solo: về LearningModesScreen
    // - Multiplayer: về MatchRoomScreen
    NavigationService.pop();
  }

  Color _getResultColor(int percentage) {
    if (percentage >= 80) return AppColors.success;
    if (percentage >= 50) return AppColors.warning;
    return AppColors.error;
  }

  IconData _getResultIcon(int percentage) {
    if (percentage >= 80) return Icons.emoji_events;
    if (percentage >= 50) return Icons.thumb_up;
    return Icons.sentiment_neutral;
  }

  String _getResultTitle(int percentage) {
    if (percentage >= 100) return 'Hoàn hảo!';
    if (percentage >= 80) return 'Xuất sắc!';
    if (percentage >= 50) return 'Tốt lắm!';
    return 'Cố gắng hơn!';
  }

  String _getResultSubtitle(int percentage) {
    if (percentage >= 100) return 'Bạn đã ghép đúng tất cả các cặp thẻ!';
    if (percentage >= 80) return 'Kết quả rất tuyệt vời!';
    if (percentage >= 50) return 'Tiếp tục luyện tập để cải thiện!';
    return 'Hãy thử lại và làm tốt hơn nhé!';
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
