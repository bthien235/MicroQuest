import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget hiển thị tab bar cho class details
///
/// Có 2 tabs:
/// - Bộ thẻ: Hiển thị danh sách study sets trong lớp
/// - Thành viên: Hiển thị danh sách thành viên trong lớp
class ClassTabBar extends StatelessWidget {
  final TabController controller;

  const ClassTabBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
      child: Container(
        height: AppDimensions.buttonHeight,
        decoration: BoxDecoration(
          color: AppColors.overlayDark.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
          border: Border.all(color: AppColors.borderLight, width: AppDimensions.borderThin),
        ),
        child: TabBar(
          controller: controller,
          indicator: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.gradientBlueStart, AppColors.gradientBlueEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: AppDimensions.spaceMedium,
                spreadRadius: AppDimensions.borderThick,
              ),
            ],
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: AppColors.transparent,
          labelColor: AppColors.textPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: AppTextStyles.tabLabel,
          unselectedLabelStyle: AppTextStyles.tabLabelUnselected,
          tabs: const [
            Tab(text: 'Bộ thẻ'),
            Tab(text: 'Thành viên'),
          ],
        ),
      ),
    );
  }
}
