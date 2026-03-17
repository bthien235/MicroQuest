import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/providers/leaderboard_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/models/user_model.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/error_view.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initData();
    });
  }

  void _initData() {
    final authProvider = context.read<AuthProvider>();
    final leaderboardProvider = context.read<LeaderboardProvider>();
    
    leaderboardProvider.setCurrentUserId(authProvider.user?.uid);
    leaderboardProvider.subscribeToUsers();
  }

  @override
  void dispose() {
    // Không unsubscribe ở đây vì provider được quản lý bởi MultiProvider
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryBackground,
      child: SafeArea(
        child: Consumer<LeaderboardProvider>(
          builder: (context, provider, _) {
            return Column(
              children: [
                _buildHeader(context, provider),
                _buildTabSelection(provider),
                const SizedBox(height: 12),
                _buildScopeInfo(provider),
                const SizedBox(height: 12),
                Expanded(child: _buildContent(provider)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, LeaderboardProvider provider) {
    final currentUser = context.watch<AuthProvider>().user;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          const Expanded(
            child: Row(
              children: [
                Icon(Icons.leaderboard, color: Colors.white, size: 28),
                SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Bảng xếp hạng',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (currentUser != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2749),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getHeaderIcon(provider.selectedType),
                    color: _getHeaderIconColor(provider.selectedType),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    provider.getDisplayValue(currentUser),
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
    );
  }

  IconData _getHeaderIcon(LeaderboardType type) {
    switch (type) {
      case LeaderboardType.longestStreak:
        return Icons.local_fire_department;
      case LeaderboardType.xp:
        return Icons.star;
      case LeaderboardType.level:
        return Icons.military_tech;
    }
  }

  Color _getHeaderIconColor(LeaderboardType type) {
    switch (type) {
      case LeaderboardType.longestStreak:
        return Colors.orange;
      case LeaderboardType.xp:
        return Colors.amber;
      case LeaderboardType.level:
        return Colors.purple;
    }
  }

  Widget _buildTabSelection(LeaderboardProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildTabButton(
            label: 'Chuỗi dài nhất',
            icon: Icons.local_fire_department,
            type: LeaderboardType.longestStreak,
            provider: provider,
          ),
          const SizedBox(width: 12),
          _buildTabButton(
            label: 'XP',
            icon: Icons.star,
            type: LeaderboardType.xp,
            provider: provider,
          ),
          const SizedBox(width: 12),
          _buildTabButton(
            label: 'Level',
            icon: Icons.military_tech,
            type: LeaderboardType.level,
            provider: provider,
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String label,
    required IconData icon,
    required LeaderboardType type,
    required LeaderboardProvider provider,
  }) {
    final isSelected = provider.selectedType == type;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setLeaderboardType(type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.secondaryBackground
                : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.borderLight,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? _getTabIconColor(type) : Colors.grey.shade500,
                size: 18,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade500,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTabIconColor(LeaderboardType type) {
    switch (type) {
      case LeaderboardType.longestStreak:
        return Colors.orange;
      case LeaderboardType.xp:
        return Colors.amber;
      case LeaderboardType.level:
        return Colors.purple;
    }
  }

  Widget _buildScopeInfo(LeaderboardProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Top 10',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sync, color: Colors.green.shade400, size: 14),
              const SizedBox(width: 4),
              Text(
                'Realtime',
                style: TextStyle(color: Colors.green.shade400, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent(LeaderboardProvider provider) {
    if (provider.usersState.isLoading) {
      return const LoadingIndicator();
    }

    if (provider.usersState.isError) {
      return ErrorView(
        message: provider.usersState.errorMessage ?? 'Có lỗi xảy ra',
        onRetry: () => provider.subscribeToUsers(),
      );
    }

    if (!provider.usersState.hasData || provider.sortedUsers.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có dữ liệu xếp hạng',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            _buildPodium(provider),
            const SizedBox(height: 16),
            _buildRankingTitle(provider),
            const SizedBox(height: 8),
            _buildLeaderboardList(provider),
            const SizedBox(height: 12),
            _buildBottomBanner(provider),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPodium(LeaderboardProvider provider) {
    final top3 = provider.top3Users;
    if (top3.length < 3) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _buildPodiumCard(
              rank: 2,
              user: top3[1],
              provider: provider,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildPodiumCard(
              rank: 1,
              user: top3[0],
              provider: provider,
              color: Colors.amber,
              isFirst: true,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildPodiumCard(
              rank: 3,
              user: top3[2],
              provider: provider,
              color: Colors.brown.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumCard({
    required int rank,
    required UserModel user,
    required LeaderboardProvider provider,
    required Color color,
    bool isFirst = false,
  }) {
    final isCurrentUser = user.uid == provider.currentUserId;
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.1)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: isCurrentUser 
              ? Colors.blue.withValues(alpha: 0.8) 
              : color.withValues(alpha: 0.5),
          width: isCurrentUser ? 3 : 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isFirst)
            const Icon(Icons.emoji_events, color: Colors.amber, size: 20),
          if (isFirst) const SizedBox(height: 4),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isCurrentUser ? Colors.blue : color,
                width: 2,
              ),
            ),
            child: ClipOval(
              child: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                  ? Image.network(
                      user.avatarUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildDefaultAvatar(),
                    )
                  : _buildDefaultAvatar(),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '#$rank',
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isCurrentUser ? 'Bạn' : user.displayName,
            style: TextStyle(
              color: isCurrentUser ? Colors.blue.shade300 : Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 2),
          Text(
            provider.getDisplayValue(user),
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: Colors.grey.shade700,
      child: const Icon(Icons.person, size: 20, color: Colors.white),
    );
  }

  Widget _buildRankingTitle(LeaderboardProvider provider) {
    String title;
    switch (provider.selectedType) {
      case LeaderboardType.longestStreak:
        title = 'Bảng xếp hạng chuỗi';
        break;
      case LeaderboardType.xp:
        title = 'Bảng xếp hạng XP';
        break;
      case LeaderboardType.level:
        title = 'Bảng xếp hạng Level';
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildLeaderboardList(LeaderboardProvider provider) {
    final top10ExcludeTop3 = provider.top10UsersExcludeTop3;
    final isCurrentUserInTop10 = provider.isCurrentUserInTop10;
    final currentUserRank = provider.currentUserRank;
    final currentUserModel = provider.currentUserModel;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Hiển thị hạng 4-10
          ...top10ExcludeTop3.asMap().entries.map((entry) {
            final index = entry.key;
            final user = entry.value;
            return _buildLeaderboardItem(
              rank: index + 4, // Bắt đầu từ hạng 4
              user: user,
              provider: provider,
            );
          }),
          
          // Nếu current user không trong top 10, hiển thị separator và user
          if (!isCurrentUserInTop10 && 
              currentUserModel != null && 
              currentUserRank != null) ...[
            const SizedBox(height: 8),
            _buildSeparator(),
            const SizedBox(height: 8),
            _buildLeaderboardItem(
              rank: currentUserRank,
              user: currentUserModel,
              provider: provider,
              showMotivation: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSeparator() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: Colors.grey.shade700,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '• • •',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 16,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardItem({
    required int rank,
    required UserModel user,
    required LeaderboardProvider provider,
    bool showMotivation = false,
  }) {
    final isCurrentUser = user.uid == provider.currentUserId;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppColors.secondaryBackground
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: isCurrentUser
              ? AppColors.primary.withValues(alpha: 0.5)
              : AppColors.borderLight,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  '$rank',
                  style: TextStyle(
                    color: rank <= 3 ? _getRankColor(rank) : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCurrentUser ? Colors.blue : Colors.grey.shade700,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                      ? Image.network(
                          user.avatarUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildDefaultAvatar(),
                        )
                      : _buildDefaultAvatar(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCurrentUser ? 'Bạn' : user.displayName,
                      style: TextStyle(
                        color: isCurrentUser ? Colors.blue.shade300 : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getSecondaryInfo(user, provider.selectedType),
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getValueBgColor(provider.selectedType),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  provider.getDisplayValue(user),
                  style: TextStyle(
                    color: _getValueTextColor(provider.selectedType),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          // Hiển thị lời động viên nếu user không trong top 10
          if (showMotivation && isCurrentUser) ...[
            const SizedBox(height: 8),
            Builder(
              builder: (context) {
                final motivation = _getMotivationData(rank);
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        motivation.icon,
                        color: motivation.iconColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          motivation.message,
                          style: TextStyle(
                            color: Colors.grey.shade300,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  ({String message, IconData icon, Color iconColor}) _getMotivationData(int rank) {
    final toTop10 = rank - 10;
    if (toTop10 <= 5) {
      return (
        message: 'Chỉ còn $toTop10 bậc nữa là vào top 10! Cố lên!',
        icon: Icons.fitness_center,
        iconColor: Colors.orange,
      );
    } else if (toTop10 <= 20) {
      return (
        message: 'Bạn đang tiến bộ! Tiếp tục học để leo hạng nhé!',
        icon: Icons.rocket_launch,
        iconColor: Colors.blue,
      );
    } else {
      return (
        message: 'Mỗi ngày một chút, bạn sẽ lên top thôi!',
        icon: Icons.star,
        iconColor: Colors.amber,
      );
    }
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.grey.shade400;
      case 3:
        return Colors.brown.shade300;
      default:
        return Colors.white;
    }
  }

  String _getSecondaryInfo(UserModel user, LeaderboardType type) {
    switch (type) {
      case LeaderboardType.longestStreak:
        return 'Lv.${user.level} • ${user.xp} XP';
      case LeaderboardType.xp:
        return 'Lv.${user.level} • ${user.longestStreak} ngày streak';
      case LeaderboardType.level:
        return '${user.xp} XP • ${user.longestStreak} ngày streak';
    }
  }

  Color _getValueBgColor(LeaderboardType type) {
    switch (type) {
      case LeaderboardType.longestStreak:
        return Colors.orange.withValues(alpha: 0.2);
      case LeaderboardType.xp:
        return Colors.amber.withValues(alpha: 0.2);
      case LeaderboardType.level:
        return Colors.purple.withValues(alpha: 0.2);
    }
  }

  Color _getValueTextColor(LeaderboardType type) {
    switch (type) {
      case LeaderboardType.longestStreak:
        return Colors.orange;
      case LeaderboardType.xp:
        return Colors.amber;
      case LeaderboardType.level:
        return Colors.purple.shade200;
    }
  }

  Widget _buildBottomBanner(LeaderboardProvider provider) {
    final currentUserRank = provider.currentUserRank;
    if (currentUserRank == null) return const SizedBox.shrink();

    String message;
    IconData icon;
    Color color;

    if (currentUserRank == 1) {
      message = 'Bạn đang dẫn đầu! Tiếp tục phát huy!';
      icon = Icons.emoji_events;
      color = Colors.amber;
    } else if (currentUserRank <= 3) {
      message = 'Bạn đang trong top 3! Cố gắng lên hạng 1!';
      icon = Icons.trending_up;
      color = AppColors.success;
    } else if (currentUserRank <= 10) {
      message = 'Bạn đang trong top 10! Giữ vững phong độ!';
      icon = Icons.star;
      color = Colors.amber;
    } else {
      final toTop10 = currentUserRank - 10;
      message = 'Còn $toTop10 bậc nữa để vào top 10. Cố lên!';
      icon = Icons.fitness_center;
      color = AppColors.primary;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.3),
            color.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.grey.shade200,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
