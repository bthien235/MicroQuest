import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget gợi ý thao tác cho flashcard learning
class FlashcardHintWidget extends StatelessWidget {
  final bool showBack;

  const FlashcardHintWidget({
    super.key,
    required this.showBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceLarge),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMedium,
          vertical: AppDimensions.paddingSmall,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: AppDimensions.borderThin,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              showBack ? Icons.touch_app : Icons.swipe,
              color: AppColors.primaryLight,
              size: AppDimensions.iconMedium,
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
            Text(
              showBack
                  ? 'Vuốt trái/phải hoặc nhấn nút bên dưới'
                  : 'Nhấn thẻ để xem nghĩa',
              style: AppTextStyles.body3.copyWith(
                color: AppColors.primaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
