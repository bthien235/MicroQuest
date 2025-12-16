import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';

/// Widget hiển thị overlay bắt đầu game
class LaserGameStartOverlay extends StatelessWidget {
  final VoidCallback onStart;

  const LaserGameStartOverlay({
    super.key,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassOverlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.rocket,
            color: AppColors.warning,
            size: AppDimensions.iconHuge,
          ),
          const SizedBox(height: AppDimensions.spaceLarge),
          Text(
            'NHIỆM VỤ',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.warning,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingSmall),
          Text(
            'BẢO VỆ LASER',
            style: AppTextStyles.heading1.copyWith(
              color: AppColors.textWhite,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLarge),
          _buildInstructionRow('ĐẠN', 'MẶT TRƯỚC THẺ'),
          const SizedBox(height: AppDimensions.paddingSmall),
          _buildInstructionRow('MỤC TIÊU', 'MẶT SAU THẺ'),
          const SizedBox(height: AppDimensions.spaceSection),
          ElevatedButton(
            onPressed: onStart,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: AppColors.shadowDark,
              padding: const EdgeInsets.symmetric(
                horizontal: 50,
                vertical: AppDimensions.paddingMedium,
              ),
            ),
            child: Text(
              'BẮT ĐẦU',
              style: AppTextStyles.button.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      width: AppDimensions.dialogInstructionWidth,
      decoration: BoxDecoration(
        color: AppColors.white10,
        borderRadius: BorderRadius.circular(AppDimensions.chipRadius),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textDisabled,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textWhite,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget hiển thị countdown trước khi bắt đầu game
class LaserGameCountdownOverlay extends StatelessWidget {
  final int countdown;
  final bool showStartText;
  final Animation<double> scaleAnimation;
  final AnimationController animationController;

  const LaserGameCountdownOverlay({
    super.key,
    required this.countdown,
    this.showStartText = false,
    required this.scaleAnimation,
    required this.animationController,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = showStartText ? 'BẮT ĐẦU' : '$countdown';
    final textColor = showStartText ? AppColors.warning : AppColors.primary;

    return Container(
      color: AppColors.shadowDark.withValues(alpha: 0.54),
      child: Center(
        child: AnimatedBuilder(
          animation: animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: scaleAnimation.value,
              child: Opacity(
                opacity: 1 - animationController.value,
                child: Text(
                  displayText,
                  style: AppTextStyles.heading1.copyWith(
                    color: textColor,
                    fontSize: showStartText
                        ? AppDimensions.iconHuge
                        : AppDimensions.gameGunWidth,
                    fontWeight: FontWeight.w900,
                    letterSpacing: showStartText ? 4 : 0,
                    shadows: [
                      BoxShadow(
                        color: textColor.withValues(alpha: 0.8),
                        blurRadius: 50,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Widget hiển thị overlay tạm dừng
class LaserGamePauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;

  const LaserGamePauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassOverlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'TẠM DỪNG',
            style: AppTextStyles.heading2.copyWith(
              color: AppColors.textWhite,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSection),
          OutlinedButton(
            onPressed: onResume,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.cyanAccent),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceDialogLarge,
                vertical: AppDimensions.paddingMedium,
              ),
            ),
            child: Text(
              'TIẾP TỤC',
              style: AppTextStyles.button.copyWith(color: AppColors.cyanAccent),
            ),
          ),
          const SizedBox(height: AppDimensions.headerItemPaddingH),
          TextButton(
            onPressed: onRestart,
            child: Text(
              'CHƠI LẠI TỪ ĐẦU',
              style: AppTextStyles.body2.copyWith(color: AppColors.textDisabled),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget hiển thị overlay game over
class LaserGameOverOverlay extends StatelessWidget {
  final int score;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const LaserGameOverOverlay({
    super.key,
    required this.score,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassOverlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'NHIỆM VỤ THẤT BẠI',
            style: AppTextStyles.heading2.copyWith(
              color: AppColors.error,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingSmall),
          Text(
            'ĐIỂM: $score',
            style: AppTextStyles.heading1.copyWith(
              color: AppColors.textWhite,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceDialogLarge),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: onExit,
                child: Text(
                  'THOÁT',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textDisabled,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceLarge),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceSection,
                    vertical: AppDimensions.paddingMedium,
                  ),
                ),
                child: Text(
                  'THỬ LẠI',
                  style: AppTextStyles.button.copyWith(
                    color: AppColors.textWhite,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget base cho glass overlay
class _GlassOverlay extends StatelessWidget {
  final Widget child;

  const _GlassOverlay({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.overlayDark,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.spaceDialog),
            margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceDialog,
            ),
            decoration: BoxDecoration(
              color: AppColors.textWhite.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
              border: Border.all(color: AppColors.white10),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
