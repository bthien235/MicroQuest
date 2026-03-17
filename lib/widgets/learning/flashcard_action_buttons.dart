import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget các nút hành động cho flashcard learning
class FlashcardActionButtons extends StatelessWidget {
  final bool isSpeaking;
  final VoidCallback onNotRemembered;
  final VoidCallback onSpeak;
  final VoidCallback onRemembered;

  const FlashcardActionButtons({
    super.key,
    required this.isSpeaking,
    required this.onNotRemembered,
    required this.onSpeak,
    required this.onRemembered,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceLarge),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.close,
            label: 'Chưa nhớ',
            color: AppColors.error,
            onTap: onNotRemembered,
          ),
          _buildActionButton(
            icon: isSpeaking ? Icons.stop : Icons.volume_up,
            label: isSpeaking ? 'Dừng' : 'Phát âm',
            color: AppColors.primary,
            onTap: onSpeak,
          ),
          _buildActionButton(
            icon: Icons.check,
            label: 'Đã nhớ',
            color: AppColors.success,
            onTap: onRemembered,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Container(
          margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceXSmall),
          padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.paddingSmall),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(
              color: color.withValues(alpha: 0.5),
              width: AppDimensions.borderThick,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: AppDimensions.iconDefault),
              const SizedBox(height: AppDimensions.spaceXSmall),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
