import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/enums/user_role.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import 'package:intl/intl.dart';
import 'edit_user_dialog.dart';
import 'user_details_dialog.dart';
import 'change_role_dialog.dart';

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
                  icon: const Icon(Icons.info_outline, size: AppDimensions.iconSmall + 2),
                  label: const Text('Chi tiết'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppDimensions.marginSmall),
                TextButton.icon(
                  onPressed: () => _showEditUserDialog(context),
                  icon: const Icon(Icons.edit, size: AppDimensions.iconSmall + 2),
                  label: const Text('Chỉnh sửa'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppDimensions.marginSmall),
                TextButton.icon(
                  onPressed: () => _showChangeRoleDialog(context),
                  icon: const Icon(Icons.admin_panel_settings, size: AppDimensions.iconSmall + 2),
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
      builder: (context) => UserDetailsDialog(user: user),
    );
  }

  void _showChangeRoleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ChangeRoleDialog(user: user),
    );
  }
}

/// Widget hiển thị badge vai trò user
class _RoleBadge extends StatelessWidget {
  final UserRole role;

  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: AppDimensions.paddingXSmall,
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
            size: AppDimensions.iconSmall - 2,
            color: role.isAdmin ? AppColors.error : AppColors.success,
          ),
          const SizedBox(width: AppDimensions.spaceXSmall),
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

/// Widget hiển thị thông tin dạng chip nhỏ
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
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppDimensions.iconSmall - 2, color: color),
          const SizedBox(width: AppDimensions.spaceXSmall),
          Text(
            label,
            style: AppTextStyles.body3.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
