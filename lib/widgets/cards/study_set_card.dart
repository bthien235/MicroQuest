import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Reusable card for displaying study set/lesson information
/// Used in library and lesson selection screens
class StudySetCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final String subtitle;
  final double? progress;
  final int cardCount;
  final int? studyCount;
  final VoidCallback? onTap;
  /// If true, shows compact horizontal layout (for ListView)
  /// If false, shows full vertical layout (for GridView)
  final bool compact;

  const StudySetCard({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    required this.subtitle,
    this.progress,
    required this.cardCount,
    this.studyCount,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: compact 
          ? const EdgeInsets.only(bottom: AppDimensions.paddingSmall)
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: compact ? _buildCompactLayout() : _buildFullLayout(),
        ),
      ),
    );
  }

  /// Compact horizontal layout for ListView (class detail)
  Widget _buildCompactLayout() {
    return Row(
      children: [
        // Icon
        Container(
          padding: const EdgeInsets.all(AppDimensions.spaceMedium),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.gradientBlueStart,
                AppColors.gradientBlueEnd,
              ],
            ),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          child: Icon(
            icon,
            color: AppColors.textPrimary,
            size: AppDimensions.iconMedium,
          ),
        ),
        const SizedBox(width: AppDimensions.spaceDefault),
        // Title & Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTextStyles.label.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppDimensions.spaceXSmall),
              Text(
                '$cardCount thẻ',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // Arrow
        const Icon(
          Icons.chevron_right,
          color: AppColors.textSecondary,
          size: AppDimensions.iconDefault,
        ),
      ],
    );
  }

  /// Full vertical layout for GridView (library)
  Widget _buildFullLayout() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Container(
          padding: const EdgeInsets.all(AppDimensions.spaceMedium),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.gradientBlueStart,
                AppColors.gradientBlueEnd,
              ],
            ),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          child: Icon(
            icon,
            color: AppColors.textPrimary,
            size: AppDimensions.iconMedium,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceSmall),

        // Title
        Text(
          title,
          style: AppTextStyles.label.copyWith(
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Description - only show if no progress to save space
        if (description != null && description!.isNotEmpty && (progress == null || progress! <= 0)) ...[
          const SizedBox(height: AppDimensions.spaceXSmall),
          Text(
            description!,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],

        const Spacer(),

        // Stats row
        Row(
          children: [
            Flexible(
              child: _buildStatChip(
                Icons.style_outlined,
                '$cardCount thẻ',
              ),
            ),
            if (studyCount != null && studyCount! > 0) ...[
              const SizedBox(width: AppDimensions.spaceSmall),
              Flexible(
                child: _buildStatChip(
                  Icons.play_circle_outline,
                  '$studyCount lượt',
                ),
              ),
            ],
          ],
        ),

        // Progress bar (if has progress)
        if (progress != null && progress! > 0) ...[
          const SizedBox(height: AppDimensions.spaceSmall),
          _buildProgressBar(),
        ],
      ],
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppColors.textSecondary,
            size: AppDimensions.iconSmall,
          ),
          const SizedBox(width: AppDimensions.spaceXSmall),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.textSmall.copyWith(
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Tiến độ',
                style: AppTextStyles.textXSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${(progress! * 100).toInt()}%',
              style: AppTextStyles.textXSmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceXSmall),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.borderDark,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress! >= 0.7
                  ? AppColors.success
                  : progress! >= 0.4
                      ? AppColors.warning
                      : AppColors.primary,
            ),
            minHeight: AppDimensions.progressBarHeightSmall,
          ),
        ),
      ],
    );
  }
}
