import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/providers/level_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/widgets/common/confirmation_dialog.dart';
import 'package:microquest/widgets/dialogs/level_progress_dialog.dart';
import 'package:microquest/widgets/dialogs/longest_streak_calendar_dialog.dart';
import 'package:microquest/widgets/dialogs/xp_history_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Load user data khi màn hình được khởi tạo
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProvider = context.read<UserProvider>();
      final levelProvider = context.read<LevelProvider>();
      // Luôn fetch để có data mới nhất
      await userProvider.fetchCurrentUser();
      // Sync level với XP thực tế
      await userProvider.syncUserLevel();
      // Load level configs nếu chưa có
      if (levelProvider.levels.isEmpty) {
        await levelProvider.fetchAllLevels();
      }
    });
  }

  void _showLevelProgressDialog() {
    LevelProgressDialog.show(context);
  }

  void _showLongestStreakDialog() {
    final userProvider = context.read<UserProvider>();
    final user = userProvider.user;
    if (user != null) {
      LongestStreakCalendarDialog.show(
        context,
        userProvider,
        user.longestStreak,
      );
    }
  }

  void _showXpHistoryDialog() {
    XpHistoryDialog.show(context);
  }

  Future<void> _handleLogout() async {
    await ConfirmationDialog.show(
      context: context,
      title: 'Đăng xuất',
      message: 'Bạn có chắc chắn muốn đăng xuất?',
      confirmText: 'Đăng xuất',
      cancelText: 'Hủy',
      confirmColor: AppColors.error,
      icon: Icons.logout,
      onConfirm: () async {
        try {
          final authProvider = context.read<AuthProvider>();
          final userProvider = context.read<UserProvider>();
          
          // Dừng realtime listeners và clear state
          userProvider.clearState();
          
          await authProvider.signOut();
          if (mounted) {
            NavigationService.pushReplacement(RouteNames.root);
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Lỗi đăng xuất: $e'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      },
    );
  }

  Future<void> _handleEditProfile() async {
    final result = await NavigationService.toEditProfile();
    if (result == true && mounted) {
      // Reload user data sau khi chỉnh sửa
      context.read<UserProvider>().fetchCurrentUser();
    }
  }

  void _showAvatarOptions(String? avatarUrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            if (avatarUrl != null && avatarUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.visibility, color: AppColors.primary),
                title: const Text(
                  'Xem avatar',
                  style: AppTextStyles.body1,
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showAvatarFullScreen(avatarUrl);
                },
              ),
            ListTile(
              leading: const Icon(Icons.edit, color: AppColors.primary),
              title: const Text(
                'Chỉnh sửa avatar',
                style: AppTextStyles.body1,
              ),
              onTap: () {
                Navigator.pop(context);
                _handleEditProfile();
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showAvatarFullScreen(String avatarUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            // Background tap to close
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                color: Colors.black87,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            // Avatar image
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: CachedNetworkImage(
                  imageUrl: avatarUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                  errorWidget: (context, url, error) {
                    return Container(
                      width: 200,
                      height: 200,
                      color: Colors.grey.shade700,
                      child: const Icon(
                        Icons.person,
                        size: 100,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
            // Close button
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.user;
        final isLoading = userProvider.isLoading;

        if (isLoading && user == null) {
          return Container(
            color: AppColors.primaryBackground,
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (user == null) {
          return Container(
            color: AppColors.primaryBackground,
            child: const Center(
              child: Text(
                'Không thể tải thông tin người dùng',
                style: AppTextStyles.body1,
              ),
            ),
          );
        }

        return Container(
          color: AppColors.primaryBackground,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (fixed)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.person, color: Colors.white, size: 28),
                          SizedBox(width: 12),
                          Text(
                            'Hồ sơ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E2749),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 18),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${user.xp} XP',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        // Profile Info Card
                        Padding(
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
                            child: Row(
                              children: [
                                // Avatar - Clickable
                                GestureDetector(
                                  onTap: () => _showAvatarOptions(user.avatarUrl),
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.primary, width: 3),
                                    ),
                                    child: ClipOval(
                                      child: user.avatarUrl != null && user.avatarUrl!.trim().isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: user.avatarUrl!.trim(),
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => Container(
                                                color: Colors.grey.shade700,
                                                child: const Center(
                                                  child: CircularProgressIndicator(
                                                    color: AppColors.primary,
                                                    strokeWidth: 2,
                                                  ),
                                                ),
                                              ),
                                              errorWidget: (context, url, error) {
                                                return Container(
                                                  color: Colors.grey.shade700,
                                                  child: const Icon(
                                                    Icons.person,
                                                    size: 40,
                                                    color: Colors.white,
                                                  ),
                                                );
                                              },
                                            )
                                          : Container(
                                              color: Colors.grey.shade700,
                                              child: const Icon(
                                                Icons.person,
                                                size: 40,
                                                color: Colors.white,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // User Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.displayName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Thành viên từ ${user.createdAt.year}',
                                        style: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 13,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Achievements Section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Thành tựu',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.cardBackground,
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusMedium,
                                  ),
                                  border: Border.all(
                                    color: AppColors.borderLight,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildAchievementItem(
                                      icon: Icons.military_tech,
                                      value: '${user.level}',
                                      label: 'Cấp',
                                      color: AppColors.warning,
                                      onTap: _showLevelProgressDialog,
                                    ),
                                    _buildAchievementDivider(),
                                    _buildAchievementItem(
                                      icon: Icons.local_fire_department,
                                      value: '${user.longestStreak}',
                                      label: 'Chuỗi dài nhất',
                                      color: Colors.orange,
                                      onTap: _showLongestStreakDialog,
                                    ),
                                    _buildAchievementDivider(),
                                    _buildAchievementItem(
                                      icon: Icons.star,
                                      value: '${user.xp}',
                                      label: 'XP',
                                      color: Colors.amber,
                                      onTap: _showXpHistoryDialog,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Settings Section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Thiết lập',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildSettingTile(
                                icon: Icons.person,
                                title: 'Thông tin cá nhân',
                                trailing: Icons.chevron_right,
                                onTap: _handleEditProfile,
                              ),
                              const SizedBox(height: 4),
                              _buildSettingTile(
                                icon: Icons.lock,
                                title: 'Đổi mật khẩu',
                                trailing: Icons.chevron_right,
                                onTap: () => NavigationService.toChangePassword(),
                              ),
                              const SizedBox(height: 4),
                              // Logout button - more prominent
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusMedium,
                                  ),
                                  border: Border.all(
                                    color: AppColors.error.withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                                child: ListTile(
                                  onTap: _handleLogout,
                                  leading: const Icon(
                                    Icons.logout,
                                    color: AppColors.error,
                                    size: 24,
                                  ),
                                  title: const Text(
                                    'Đăng xuất',
                                    style: TextStyle(
                                      color: AppColors.error,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                    color: AppColors.error,
                                    size: 20,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // About Us Section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusMedium,
                              ),
                              border: Border.all(color: AppColors.borderLight, width: 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Colors.grey.shade500,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Về chúng tôi • MicroQuest v1.0',
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 13,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAchievementItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementDivider() {
    return Container(
      width: 1,
      height: 60,
      color: AppColors.borderLight,
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    IconData? trailing,
    String? trailingText,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight, width: 1),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: isDestructive ? Colors.red : Colors.white,
          size: 24,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDestructive ? Colors.red : Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: trailingText != null
            ? Text(
                trailingText,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              )
            : Icon(
                trailing ?? Icons.chevron_right,
                color: Colors.grey.shade600,
                size: 20,
              ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }
}
