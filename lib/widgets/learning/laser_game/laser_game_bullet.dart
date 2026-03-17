import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/laser_game_model.dart';

/// Widget hiển thị đạn laser trong game
class LaserGameBullet extends StatelessWidget {
  final BulletModel bullet;

  const LaserGameBullet({
    super.key,
    required this.bullet,
  });

  @override
  Widget build(BuildContext context) {
    final dx = bullet.targetX - bullet.x;
    final dy = bullet.targetY - bullet.y;
    final angle = atan2(dy, dx);

    return Positioned(
      left: bullet.x,
      top: bullet.y,
      child: Transform.rotate(
        angle: angle + pi / 2,
        child: Container(
          width: AppDimensions.gameBulletWidth,
          height: AppDimensions.gameBulletHeight,
          decoration: BoxDecoration(
            color: AppColors.textWhite,
            borderRadius: BorderRadius.circular(AppDimensions.borderExtraThick),
            boxShadow: [
              const BoxShadow(
                color: AppColors.warning,
                blurRadius: 10,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: AppColors.warning.withValues(alpha: 0.5),
                blurRadius: 20,
                spreadRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
