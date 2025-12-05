import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Widget hiển thị indicator khi vuốt flashcard
class FlashcardSwipeIndicators extends StatelessWidget {
  final bool? swipeDirection; // true = right, false = left, null = none

  const FlashcardSwipeIndicators({
    super.key,
    this.swipeDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Indicator bên trái (chưa nhớ)
        AnimatedOpacity(
          opacity: swipeDirection == false ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.close,
              color: AppColors.error,
              size: AppDimensions.iconLarge,
            ),
          ),
        ),
        // Indicator bên phải (đã nhớ)
        AnimatedOpacity(
          opacity: swipeDirection == true ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: AppColors.success,
              size: AppDimensions.iconLarge,
            ),
          ),
        ),
      ],
    );
  }
}
