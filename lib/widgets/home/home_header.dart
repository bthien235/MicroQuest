import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/routes/route_names.dart';

/// Header widget hiển thị icon home, title và btn nhiệm vụ
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.cardPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                const Icon(Icons.home, color: AppColors.textPrimary, size: AppDimensions.iconLarge - 4),
                const SizedBox(width: AppDimensions.spaceMedium),
                Flexible(
                  child: Text(
                    'Trang chủ',
                    style: AppTextStyles.heading2.copyWith(fontSize: 22),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          _buildMissionButton(context),
        ],
      ),
    );
  }

  Widget _buildMissionButton(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, RouteNames.mission);
      },
      borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.headerItemPaddingH,
          vertical: AppDimensions.spaceXSmall + 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.headerBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
        ),
        child: Row(
          children: [
            const Icon(Icons.flag, color: AppColors.warning, size: AppDimensions.iconSmall + 2),
            const SizedBox(width: AppDimensions.spaceXSmall + 2),
            Text(
              'Nhiệm vụ',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
