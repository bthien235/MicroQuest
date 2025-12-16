import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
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
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceMedium),
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(
          color: isTeacher
              ? AppColors.amber.withValues(alpha: 0.5)
              : AppColors.borderLight,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        child: Row(
          children: [
            Container(
              width: AppDimensions.iconXLarge,
              height: AppDimensions.iconXLarge,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isTeacher
                      ? [AppColors.amber, AppColors.streakOrangeLight]
                      : [AppColors.blue600, AppColors.blue400],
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
            const SizedBox(width: AppDimensions.spaceMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isTeacher) ...[
                        const SizedBox(width: AppDimensions.spaceSmall),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingSmall,
                            vertical: AppDimensions.paddingXSmall,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(
                              AppDimensions.chipRadius,
                            ),
                          ),
                          child: Text(
                            'Giáo viên',
                            style: AppTextStyles.textXSmall.copyWith(
                              color: AppColors.amber,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: AppDimensions.spaceXSmall),
                    Row(
                      children: [
                        Icon(
                          Icons.emoji_events,
                          color: AppColors.textSecondary,
                          size: AppDimensions.iconSmall,
                        ),
                        const SizedBox(width: AppDimensions.spaceXSmall),
                        Flexible(
                          child: Text(
                            'Tiến độ: $progress%',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceMedium,
                  vertical: AppDimensions.spaceSmall,
                ),
                decoration: BoxDecoration(
                  color: progress! >= 70
                      ? AppColors.success.withValues(alpha: 0.2)
                      : progress! >= 40
                          ? AppColors.warning.withValues(alpha: 0.2)
                          : AppColors.error.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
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
                  PopupMenuItem<String>(
                    value: 'remove',
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_remove,
                          color: AppColors.error,
                          size: AppDimensions.iconMedium,
                        ),
                        const SizedBox(width: AppDimensions.spaceMedium),
                        Text(
                          'Xóa khỏi lớp',
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
