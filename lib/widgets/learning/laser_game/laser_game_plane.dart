import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/helpers/laser_game_helper.dart';
import '../../../models/laser_game_model.dart';

/// Widget hiển thị máy bay địch trong game Laser
class LaserGamePlane extends StatelessWidget {
  final PlaneModel plane;
  final VoidCallback onTap;

  const LaserGamePlane({
    super.key,
    required this.plane,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = plane.back.length > 12
        ? '${plane.back.substring(0, 12)}..'
        : plane.back;

    return Positioned(
      left: plane.x,
      top: plane.y,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: LaserGameHelper.planeWidth,
          height: LaserGameHelper.planeHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _buildPlaneBody(),
              _buildSideLines(),
              _buildPlaneContent(displayText),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaneBody() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.laserGameBgDark.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        border: Border.all(
          color: AppColors.error,
          width: AppDimensions.borderMedium,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.error.withValues(alpha: 0.4),
            blurRadius: AppDimensions.headerItemPaddingH,
          ),
        ],
      ),
    );
  }

  Widget _buildSideLines() {
    return Stack(
      children: [
        Positioned(
          left: AppDimensions.gamePlaneSideLineOffset,
          top: AppDimensions.gamePlaneSideLinePadding,
          bottom: AppDimensions.gamePlaneSideLinePadding,
          child: Container(
            width: AppDimensions.gamePlaneSideLineWidth,
            color: AppColors.error.withValues(alpha: 0.5),
          ),
        ),
        Positioned(
          right: AppDimensions.gamePlaneSideLineOffset,
          top: AppDimensions.gamePlaneSideLinePadding,
          bottom: AppDimensions.gamePlaneSideLinePadding,
          child: Container(
            width: AppDimensions.gamePlaneSideLineWidth,
            color: AppColors.error.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaneContent(String displayText) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.smart_toy,
          color: AppColors.white70,
          size: 14,
        ),
        const SizedBox(height: AppDimensions.borderThick),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingSmall,
          ),
          child: Text(
            displayText,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textWhite,
              fontWeight: FontWeight.bold,
              fontSize: 11,
              shadows: [const Shadow(color: AppColors.error, blurRadius: 4)],
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
