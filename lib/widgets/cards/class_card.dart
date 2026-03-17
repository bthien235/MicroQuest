import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/class_model.dart';

/// Reusable card for displaying class information
class ClassCard extends StatelessWidget {
  final ClassModel classModel;
  final VoidCallback? onTap;

  const ClassCard({super.key, required this.classModel, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.cardBackground,
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.marginMedium,
        vertical: AppDimensions.marginSmall,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSmall,
                      ),
                    ),
                    child: const Icon(
                      Icons.school,
                      color: AppColors.primary,
                      size: AppDimensions.iconLarge,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          classModel.name,
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppDimensions.paddingXSmall),
                        Text(
                          classModel.teacherName,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceSmall),
              Text(
                classModel.description,
                style: AppTextStyles.body2,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppDimensions.spaceSmall),
              Row(
                children: [
                  const Icon(
                    Icons.people,
                    size: AppDimensions.iconSmall,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(width: AppDimensions.paddingXSmall),
                  Flexible(
                    child: Text(
                      '${classModel.memberCount} thành viên',
                      style: AppTextStyles.caption,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceDefault),
                  const Icon(
                    Icons.style,
                    size: AppDimensions.iconSmall,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(width: AppDimensions.paddingXSmall),
                  Flexible(
                    child: Text(
                      '${classModel.lessonCount} bộ thẻ',
                      style: AppTextStyles.caption,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
