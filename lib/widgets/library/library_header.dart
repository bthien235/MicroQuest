import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Header widget for Library screen
class LibraryHeader extends StatelessWidget {
  final int lessonCount;
  final int classCount;

  const LibraryHeader({
    super.key,
    required this.lessonCount,
    required this.classCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingLarge,
        AppDimensions.paddingMedium,
        AppDimensions.paddingLarge,
        AppDimensions.paddingSmall,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(
                Icons.library_books,
                color: AppColors.textPrimary,
                size: AppDimensions.iconLarge,
              ),
              SizedBox(width: AppDimensions.spaceSmall),
              Text('Thư viện', style: AppTextStyles.heading1),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingSmall,
              vertical: AppDimensions.paddingXSmall,
            ),
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.circular(
                AppDimensions.radiusCircular,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.book,
                  color: AppColors.warning,
                  size: AppDimensions.iconSmall,
                ),
                const SizedBox(width: AppDimensions.paddingXSmall),
                Text(
                  '$lessonCount bộ • $classCount lớp',
                  style: AppTextStyles.buttonSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
