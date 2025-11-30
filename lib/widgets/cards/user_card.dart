import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Reusable card for displaying user/member information
/// Used in class details and member lists
class UserCard extends StatelessWidget {
  final String name;
  final String role;
  final String avatar;
  final int? progress;
  final bool isTeacher;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  const UserCard({
    super.key,
    required this.name,
    required this.role,
    required this.avatar,
    this.progress,
    this.isTeacher = false,
    this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTeacher
              ? Colors.amber.withValues(alpha: 0.5)
              : AppColors.borderLight,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isTeacher
                      ? [Colors.amber.shade600, Colors.amber.shade400]
                      : [Colors.blue.shade600, Colors.blue.shade400],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  avatar,
                  style: AppTextStyles.heading2.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name,
                        style: AppTextStyles.body1.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isTeacher) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Giáo viên',
                            style: TextStyle(
                              color: Colors.amber,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: AppColors.textSecondary,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tiến độ: $progress%',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (progress != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: progress! >= 70
                      ? AppColors.success.withValues(alpha: 0.2)
                      : progress! >= 40
                      ? AppColors.warning.withValues(alpha: 0.2)
                      : AppColors.error.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$progress%',
                  style: AppTextStyles.body2.copyWith(
                    color: progress! >= 70
                        ? AppColors.success
                        : progress! >= 40
                        ? AppColors.warning
                        : AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (onRemove != null && !isTeacher)
              PopupMenuButton<String>(
                color: AppColors.cardBackground,
                onSelected: (value) {
                  if (value == 'remove') {
                    onRemove?.call();
                  }
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem<String>(
                    value: 'remove',
                    child: Row(
                      children: [
                        Icon(Icons.person_remove, color: AppColors.error, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'Xóa khỏi lớp',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ],
                icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}
