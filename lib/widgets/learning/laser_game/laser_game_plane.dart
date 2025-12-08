import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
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
        color: const Color(0xFF2A0909).withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.error.withOpacity(0.4),
            blurRadius: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildSideLines() {
    return Stack(
      children: [
        Positioned(
          left: 4,
          top: 15,
          bottom: 15,
          child: Container(
            width: 2,
            color: AppColors.error.withOpacity(0.5),
          ),
        ),
        Positioned(
          right: 4,
          top: 15,
          bottom: 15,
          child: Container(
            width: 2,
            color: AppColors.error.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaneContent(String displayText) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.smart_toy, color: Colors.white70, size: 14),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            displayText,
            style: AppTextStyles.caption.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 11,
              shadows: [const Shadow(color: Colors.red, blurRadius: 4)],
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
