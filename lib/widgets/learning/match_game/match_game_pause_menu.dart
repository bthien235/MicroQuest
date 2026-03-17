import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';

/// Widget hiển thị menu pause
class MatchGamePauseMenu extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const MatchGamePauseMenu({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.shadowDark.withValues(alpha: 0.54),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Container(
          width: AppDimensions.gamePauseMenuWidth,
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.paddingLarge),
            border: Border.all(
              color: AppColors.primary,
              width: AppDimensions.borderThick,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowDark.withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.pause_circle_filled,
                size: AppDimensions.iconHuge,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppDimensions.paddingMedium),
              const Text('TẠM DỪNG', style: AppTextStyles.heading2),
              const SizedBox(height: AppDimensions.spaceDialog),
              _MenuButton(
                label: 'Tiếp tục',
                icon: Icons.play_arrow,
                color: AppColors.success,
                onTap: onResume,
              ),
              const SizedBox(height: AppDimensions.paddingMedium),
              _MenuButton(
                label: 'Chơi lại',
                icon: Icons.refresh,
                color: AppColors.info,
                onTap: onRestart,
              ),
              const SizedBox(height: AppDimensions.paddingMedium),
              _MenuButton(
                label: 'Thoát',
                icon: Icons.exit_to_app,
                color: AppColors.error,
                onTap: onExit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.menuButtonPaddingV,
            horizontal: AppDimensions.menuButtonPaddingH,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            color: color.withValues(alpha: 0.1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: AppDimensions.headerItemPaddingH),
              Text(
                label,
                style: AppTextStyles.button.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
