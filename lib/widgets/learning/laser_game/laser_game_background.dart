import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/laser_game_model.dart';

/// Widget hiển thị nền không gian với các ngôi sao
class LaserGameBackground extends StatelessWidget {
  final List<StarModel> stars;

  const LaserGameBackground({
    super.key,
    required this.stars,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, 0.2),
              radius: 1.5,
              colors: [AppColors.laserGameBgStart, AppColors.laserGameBgEnd],
            ),
          ),
        ),
        CustomPaint(
          painter: _StarFieldPainter(stars),
          size: Size.infinite,
        ),
      ],
    );
  }
}

class _StarFieldPainter extends CustomPainter {
  final List<StarModel> stars;

  _StarFieldPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.textWhite;
    for (var star in stars) {
      paint.color = AppColors.textWhite.withValues(alpha: star.opacity);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
