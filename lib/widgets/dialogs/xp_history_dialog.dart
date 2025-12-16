import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/api/mission_progress_api.dart';
import 'package:microquest/repositories/mission_repository.dart';
import 'package:microquest/models/mission_model.dart';
import 'package:intl/intl.dart';

/// Model cho XP activity item từ mission progress
class XpActivityItem {
  final String missionId;
  final String missionTitle;
  final int xpEarned;
  final int timesCompleted;
  final DateTime completedAt;

  XpActivityItem({
    required this.missionId,
    required this.missionTitle,
    required this.xpEarned,
    required this.timesCompleted,
    required this.completedAt,
  });
}

/// Dialog hiển thị lịch sử hoạt động XP với phân trang
class XpHistoryDialog extends StatefulWidget {
  const XpHistoryDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const XpHistoryDialog(),
    );
  }

  @override
  State<XpHistoryDialog> createState() => _XpHistoryDialogState();
}

class _XpHistoryDialogState extends State<XpHistoryDialog> {
  final MissionProgressApi _progressApi = MissionProgressApi();
  final MissionRepository _missionRepository = MissionRepository();
  List<XpActivityItem> _allActivities = [];
  bool _isLoading = true;
  int _currentPage = 1;
  static const int _itemsPerPage = 10;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final uid = authProvider.user?.uid;

    if (uid == null || uid.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      // Lấy tất cả mission progress với status = completed
      final progressList = await _progressApi.getCompletedProgress(uid);

      // Lấy thông tin mission để có title và xpReward
      final missions = await _missionRepository.getAllMissions();
      final missionMap = <String, MissionModel>{};
      for (final mission in missions) {
        missionMap[mission.id] = mission;
      }

      final activities = <XpActivityItem>[];

      for (final progress in progressList) {
        final mission = missionMap[progress.missionId];
        if (mission != null && progress.lastCompletedAt != null) {
          activities.add(XpActivityItem(
            missionId: progress.missionId,
            missionTitle: mission.title,
            xpEarned: mission.xpReward,
            timesCompleted: progress.timesCompleted,
            completedAt: progress.lastCompletedAt!,
          ));
        }
      }

      // Sắp xếp theo thời gian mới nhất
      activities.sort((a, b) => b.completedAt.compareTo(a.completedAt));

      setState(() {
        _allActivities = activities;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<XpActivityItem> get _paginatedActivities {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex =
        (startIndex + _itemsPerPage).clamp(0, _allActivities.length);
    return _allActivities.sublist(startIndex, endIndex);
  }

  int get _totalPages {
    return (_allActivities.length / _itemsPerPage).ceil().clamp(1, 999);
  }

  void _previousPage() {
    if (_currentPage > 1) {
      setState(() => _currentPage--);
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      setState(() => _currentPage++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.9).clamp(280.0, 420.0);
    final dialogMaxHeight = (screenSize.height * 0.75).clamp(300.0, 500.0);

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: dialogMaxHeight),
        padding: const EdgeInsets.all(AppDimensions.cardPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            Flexible(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : _allActivities.isEmpty
                      ? _buildEmptyState()
                      : _buildActivityList(),
            ),
            if (!_isLoading && _allActivities.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildPagination(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Colors.amber, Color(0xFFFFD93D)],
              ).createShader(bounds),
              child: const Icon(
                Icons.star,
                color: AppColors.textPrimary,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Lịch sử XP',
              style: AppTextStyles.heading3,
            ),
          ],
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close, color: Colors.grey.shade400),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 48,
            color: Colors.grey.shade600,
          ),
          const SizedBox(height: 12),
          Text(
            'Chưa có hoạt động nào',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hoàn thành nhiệm vụ để nhận XP',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityList() {
    return ListView.separated(
      shrinkWrap: true,
      itemCount: _paginatedActivities.length,
      separatorBuilder: (context, index) => const Divider(
        color: AppColors.borderLight,
        height: 1,
      ),
      itemBuilder: (context, index) {
        final activity = _paginatedActivities[index];
        return _buildActivityItem(activity);
      },
    );
  }

  Widget _buildActivityItem(XpActivityItem activity) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // Mission icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.task_alt,
              color: AppColors.success,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.missionTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (activity.timesCompleted > 1) ...[
                      Text(
                        'x${activity.timesCompleted}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        ' • ',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                        ),
                      ),
                    ],
                    Text(
                      dateFormat.format(activity.completedAt),
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // XP earned
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 14),
                const SizedBox(width: 2),
                Text(
                  '+${activity.xpEarned}',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _currentPage > 1 ? _previousPage : null,
          icon: Icon(
            Icons.chevron_left,
            color:
                _currentPage > 1 ? Colors.grey.shade400 : Colors.grey.shade700,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF2D3748),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$_currentPage / $_totalPages',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _currentPage < _totalPages ? _nextPage : null,
          icon: Icon(
            Icons.chevron_right,
            color: _currentPage < _totalPages
                ? Colors.grey.shade400
                : Colors.grey.shade700,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }
}
