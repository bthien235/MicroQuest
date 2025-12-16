import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/widgets/buttons/primary_button.dart';

/// Widget hiển thị card bài học hiện tại với progress bar
class CurrentLessonCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progressValue;
  final bool hasProgress;
  final VoidCallback onContinue;
  final VoidCallback onChangeLesson;

  const CurrentLessonCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.progressValue,
    required this.hasProgress,
    required this.onContinue,
    required this.onChangeLesson,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle(),
            const SizedBox(height: 8),
            _buildSubtitle(),
            const SizedBox(height: 16),
            _buildProgressBar(),
            const SizedBox(height: 16),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      title,
      style: AppTextStyles.heading3,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildSubtitle() {
    return Row(
      children: [
        const Icon(Icons.book, color: AppColors.textSecondary, size: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            subtitle,
            style: AppTextStyles.body2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: progressValue,
        minHeight: 8,
        backgroundColor: const Color(0xFF2D3748),
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            text: 'Tiếp tục',
            icon: Icons.play_arrow,
            backgroundColor: AppColors.success,
            onPressed: onContinue,
          ),
        ),
        const SizedBox(width: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.secondaryBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          ),
          child: IconButton(
            onPressed: onChangeLesson,
            icon: const Icon(
              Icons.change_circle_outlined,
              color: AppColors.textPrimary,
            ),
            padding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }
}
