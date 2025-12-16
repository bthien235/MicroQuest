import 'package:flutter/material.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/widgets/cards/stat_card.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Widget hiển thị header card của class với thông tin tổng quan
///
/// Hiển thị:
/// - Icon và tên lớp học
/// - Số lượng thành viên
/// - Mô tả lớp học
/// - Thống kê (số bộ thẻ, % hoàn thành)
class ClassHeaderCard extends StatelessWidget {
  final ClassModel classModel;

  const ClassHeaderCard({super.key, required this.classModel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.marginMedium),
      padding: const EdgeInsets.all(AppDimensions.cardPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.gradientBlueStart, AppColors.gradientBlueEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + Name + Member count
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMedium),
                decoration: BoxDecoration(
                  color: AppColors.overlayLight,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                ),
                child: const Icon(
                  Icons.school,
                  color: AppColors.textPrimary,
                  size: AppDimensions.iconLarge,
                ),
              ),
              const SizedBox(width: AppDimensions.spaceMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classModel.name,
                      style: AppTextStyles.heading1,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimensions.spaceXSmall),
                    Row(
                      children: [
                        const Icon(
                          Icons.people,
                          color: AppColors.textPrimary,
                          size: AppDimensions.iconSmall,
                        ),
                        const SizedBox(width: AppDimensions.spaceXSmall),
                        Flexible(
                          child: Text(
                            '${classModel.memberCount} thành viên',
                            style: AppTextStyles.body2.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          // Description
          Text(
            classModel.description,
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textPrimary,
              height: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          // Stats
          Row(
            children: [
              Flexible(
                child: StatCard(
                  icon: Icons.style,
                  label: 'Bộ thẻ',
                  value: '${classModel.lessonCount}',
                ),
              ),
              const SizedBox(width: AppDimensions.spaceXLarge),
              const Flexible(
                child: StatCard(
                  icon: Icons.emoji_events,
                  label: 'Hoàn thành',
                  value: '75%',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
