import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../models/enums/user_role.dart';
import '../../providers/user_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';

/// Dialog thay đổi vai trò user
class ChangeRoleDialog extends StatelessWidget {
  final UserModel user;

  const ChangeRoleDialog({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      title: Text(
        'Thay đổi vai trò',
        style: AppTextStyles.heading2.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chọn vai trò mới cho ${user.displayName}:',
            style: AppTextStyles.body1.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.marginMedium),
          _RoleOption(
            icon: Icons.person,
            iconColor: AppColors.success,
            title: 'Người dùng',
            isSelected: user.isUser,
            onTap: () {
              if (!user.isUser) {
                _changeRole(context, UserRole.user);
              }
            },
          ),
          _RoleOption(
            icon: Icons.admin_panel_settings,
            iconColor: AppColors.error,
            title: 'Quản trị viên',
            isSelected: user.isAdmin,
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
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
          ),
          child: const Text('Hủy'),
        ),
      ],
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

class _RoleOption extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleOption({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: AppTextStyles.body1.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppColors.success)
          : null,
      onTap: onTap,
    );
  }
}

