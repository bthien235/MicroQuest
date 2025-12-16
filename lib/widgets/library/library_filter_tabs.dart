import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/enums/library_filter.dart';
import 'package:microquest/models/enums/library_content_filter.dart';

/// Filter tabs widget for Library screen
class LibraryFilterTabs extends StatelessWidget {
  final LibraryFilter selectedFilter;
  final ValueChanged<LibraryFilter> onFilterChanged;
  final Set<LibraryContentFilter> selectedContentFilters;
  final ValueChanged<LibraryContentFilter> onContentFilterToggle;

  const LibraryFilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.selectedContentFilters,
    required this.onContentFilterToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Library filters (all, mine, saved)
            ...LibraryFilter.values.map((filter) {
              return Padding(
                padding: const EdgeInsets.only(right: AppDimensions.spaceXSmall),
                child: InkWell(
                  onTap: () => onFilterChanged(filter),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingSmall + 2,
                      vertical: AppDimensions.spaceXSmall + 2,
                    ),
                    decoration: BoxDecoration(
                      color: selectedFilter == filter
                          ? AppColors.secondaryBackground
                          : AppColors.transparent,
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
                      style: AppTextStyles.caption.copyWith(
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
            }),

            // Divider
            Container(
              height: AppDimensions.dividerHeightSmall,
              width: AppDimensions.dividerThickness,
              margin: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceXSmall),
              color: AppColors.borderLight,
            ),

            // Content type filters (studySets, classes)
            ...LibraryContentFilter.values.map((contentFilter) {
              final isSelected = selectedContentFilters.contains(contentFilter);
              return Padding(
                padding: const EdgeInsets.only(right: AppDimensions.spaceXSmall),
                child: InkWell(
                  onTap: () => onContentFilterToggle(contentFilter),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingSmall + 2,
                      vertical: AppDimensions.spaceXSmall + 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryLight.withValues(alpha: 0.2)
                          : AppColors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusCircular,
                      ),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Text(
                      contentFilter.displayName,
                      style: AppTextStyles.caption.copyWith(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
