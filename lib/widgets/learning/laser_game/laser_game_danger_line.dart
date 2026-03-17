import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';

/// Widget hiển thị vạch nguy hiểm trong game Laser
class LaserGameDangerLine extends StatelessWidget {
  final double dangerLineY;

  const LaserGameDangerLine({
    super.key,
    required this.dangerLineY,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: dangerLineY,
      left: 0,
      right: 0,
      child: Column(
        children: [
          Container(
            height: AppDimensions.borderThin,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.transparent,
                  AppColors.error.withValues(alpha: 0.8),
                  AppColors.error,
                  AppColors.error.withValues(alpha: 0.8),
                  AppColors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.error.withValues(alpha: 0.6),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          Text(
            "VÙNG NGUY HIỂM",
            style: AppTextStyles.caption.copyWith(
              color: AppColors.error.withValues(alpha: 0.5),
              fontSize: 10,
              letterSpacing: 3,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
