import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';

/// Widget hiển thị thống kê cho admin
class AdminStatsCard extends StatelessWidget {
  final int totalUsers;
  final int totalAdmins;
  final int totalRegularUsers;

  const AdminStatsCard({
    super.key,
    required this.totalUsers,
    required this.totalAdmins,
    required this.totalRegularUsers,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thống kê hệ thống',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    icon: Icons.people,
                    label: 'Tổng người dùng',
                    value: totalUsers.toString(),
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppDimensions.marginMedium),
                Expanded(
                  child: _StatItem(
                    icon: Icons.admin_panel_settings,
                    label: 'Quản trị viên',
                    value: totalAdmins.toString(),
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(width: AppDimensions.marginMedium),
                Expanded(
                  child: _StatItem(
                    icon: Icons.person,
                    label: 'Người dùng',
                    value: totalRegularUsers.toString(),
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: AppDimensions.iconLarge),
          const SizedBox(height: AppDimensions.marginSmall),
          Text(
            value,
            style: AppTextStyles.heading1.copyWith(color: color),
          ),
          const SizedBox(height: AppDimensions.spaceSmall),
          Text(
            label,
            style: AppTextStyles.body3.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
