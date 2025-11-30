import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/enums/library_filter.dart';

/// Filter tabs widget for Library screen
class LibraryFilterTabs extends StatelessWidget {
  final LibraryFilter selectedFilter;
  final ValueChanged<LibraryFilter> onFilterChanged;

  const LibraryFilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
      ),
      child: Row(
        children: LibraryFilter.values.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(
              right: AppDimensions.spaceSmall,
            ),
            child: InkWell(
              onTap: () => onFilterChanged(filter),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingMedium,
                  vertical: AppDimensions.paddingSmall,
                ),
                decoration: BoxDecoration(
                  color: selectedFilter == filter
                      ? AppColors.secondaryBackground
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusCircular,
                  ),
                  border: Border.all(
                    color: selectedFilter == filter
                        ? AppColors.success
                        : AppColors.borderLight,
                  ),
                ),
                child: Text(
                  filter.displayName,
                  style: AppTextStyles.body3.copyWith(
                    color: selectedFilter == filter
                        ? AppColors.success
                        : AppColors.textSecondary,
                    fontWeight: selectedFilter == filter
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
