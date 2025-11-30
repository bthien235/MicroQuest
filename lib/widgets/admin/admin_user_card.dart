import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../models/enums/user_role.dart';
import '../../providers/user_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import 'package:intl/intl.dart';
import 'edit_user_dialog.dart';

/// Card hiển thị thông tin user cho admin
class AdminUserCard extends StatelessWidget {
  final UserModel user;

  const AdminUserCard({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 24,
                  backgroundColor: user.isAdmin
                      ? AppColors.error.withValues(alpha: 0.2)
                      : AppColors.primary.withValues(alpha: 0.2),
                  child: Text(
                    user.displayName.isNotEmpty
                        ? user.displayName[0].toUpperCase()
                        : '?',
                    style: AppTextStyles.heading2.copyWith(
                      color: user.isAdmin ? AppColors.error : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.marginMedium),

                // User info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user.displayName,
                              style: AppTextStyles.heading3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _RoleBadge(role: user.role),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceSmall),
                      Text(
                        user.email,
                        style: AppTextStyles.body3.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.marginMedium),

            // Stats
            Row(
              children: [
                _InfoChip(
                  icon: Icons.emoji_events,
                  label: '${user.xp} XP',
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppDimensions.marginSmall),
                _InfoChip(
                  icon: Icons.local_fire_department,
                  label: '${user.streak} ngày',
                  color: AppColors.error,
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.marginSmall),

            // Created date
            Text(
              'Tham gia: ${DateFormat('dd/MM/yyyy').format(user.createdAt)}',
              style: AppTextStyles.body3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            // Actions
            const SizedBox(height: AppDimensions.marginMedium),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showUserDetails(context),
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: const Text('Chi tiết'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppDimensions.marginSmall),
                TextButton.icon(
                  onPressed: () => _showEditUserDialog(context),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Chỉnh sửa'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppDimensions.marginSmall),
                TextButton.icon(
                  onPressed: () => _showChangeRoleDialog(context),
                  icon: const Icon(Icons.admin_panel_settings, size: 18),
                  label: const Text('Vai trò'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.warning,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditUserDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => EditUserDialog(user: user),
    );
  }

  void _showUserDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        title: Text('Thông tin ${user.displayName}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow('UID', user.uid),
              _DetailRow('Email', user.email),
              _DetailRow('Vai trò', user.role.displayName),
              _DetailRow('Tổng XP', user.xp.toString()),
              _DetailRow('Streak hiện tại', '${user.streak} ngày'),
              _DetailRow('Streak dài nhất', '${user.longestStreak} ngày'),
              _DetailRow(
                'Tham gia',
                DateFormat('dd/MM/yyyy HH:mm').format(user.createdAt),
              ),
              _DetailRow(
                'Hoạt động gần nhất',
                DateFormat('dd/MM/yyyy HH:mm').format(user.lastActiveDate),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showChangeRoleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        title: const Text('Thay đổi vai trò'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chọn vai trò mới cho ${user.displayName}:',
              style: AppTextStyles.body1,
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Người dùng'),
              trailing: user.isUser
                  ? const Icon(Icons.check, color: AppColors.success)
                  : null,
              onTap: () {
                if (!user.isUser) {
                  _changeRole(context, UserRole.user);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Quản trị viên'),
              trailing: user.isAdmin
                  ? const Icon(Icons.check, color: AppColors.success)
                  : null,
              onTap: () {
                if (!user.isAdmin) {
                  _changeRole(context, UserRole.admin);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }

  void _changeRole(BuildContext context, UserRole newRole) {
    final userProvider = context.read<UserProvider>();
    
    Navigator.pop(context); // Đóng dialog

    userProvider.updateUserRole(user.uid, newRole).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã thay đổi vai trò của ${user.displayName} thành ${newRole.displayName}',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${error.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    });
  }
}

class _RoleBadge extends StatelessWidget {
  final UserRole role;

  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: role.isAdmin
            ? AppColors.error.withValues(alpha: 0.1)
            : AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            role.isAdmin ? Icons.admin_panel_settings : Icons.person,
            size: 14,
            color: role.isAdmin ? AppColors.error : AppColors.success,
          ),
          const SizedBox(width: 4),
          Text(
            role.displayName,
            style: AppTextStyles.body3.copyWith(
              color: role.isAdmin ? AppColors.error : AppColors.success,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.body3.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.marginSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body1,
            ),
          ),
        ],
      ),
    );
  }
}
