import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import 'admin_common_widgets.dart';

/// Dialog hiển thị chi tiết thông tin user
class UserDetailsDialog extends StatelessWidget {
  final UserModel user;

  const UserDetailsDialog({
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
        'Thông tin ${user.displayName}',
        style: AppTextStyles.heading2.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AdminDetailRow(label: 'UID', value: user.uid, labelWidth: 150),
            AdminDetailRow(label: 'Email', value: user.email, labelWidth: 150),
            AdminDetailRow(
              label: 'Vai trò',
              value: user.role.displayName,
              labelWidth: 150,
            ),
            AdminDetailRow(
              label: 'Tổng XP',
              value: user.xp.toString(),
              labelWidth: 150,
            ),
            AdminDetailRow(
              label: 'Streak hiện tại',
              value: '${user.streak} ngày',
              labelWidth: 150,
            ),
            AdminDetailRow(
              label: 'Streak dài nhất',
              value: '${user.longestStreak} ngày',
              labelWidth: 150,
            ),
            AdminDetailRow(
              label: 'Tham gia',
              value: DateFormat('dd/MM/yyyy HH:mm').format(user.createdAt),
              labelWidth: 150,
            ),
            AdminDetailRow(
              label: 'Hoạt động gần nhất',
              value: DateFormat('dd/MM/yyyy HH:mm').format(user.lastActiveDate),
              labelWidth: 150,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
          ),
          child: const Text('Đóng'),
        ),
      ],
    );
  }
}

