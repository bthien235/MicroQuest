import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/helpers/match_game_helper.dart';
import '../../../models/falling_card_model.dart';

/// CustomPainter để vẽ các thẻ đang rơi
class FallingCardsPainter extends CustomPainter {
  final List<FallingCardModel> cards;

  FallingCardsPainter({required this.cards});

  @override
  void paint(Canvas canvas, Size size) {
    for (final card in cards) {
      if (card.shouldRemove) continue;
      _drawCard(canvas, card);
    }
  }

  void _drawCard(Canvas canvas, FallingCardModel card) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        card.x,
        card.y,
        MatchGameHelper.cardWidth,
        MatchGameHelper.cardHeight,
      ),
      const Radius.circular(AppDimensions.radiusMedium),
    );

    final cardColor = _getCardColor(card);

    // Shadow
    final shadowPaint = Paint()
      ..color = cardColor.withValues(alpha: 0.4)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        (card.isSelected || card.isWrong) ? 15 : 8,
      );
    canvas.drawRRect(rect, shadowPaint);

    // Gradient fill
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          cardColor.withValues(alpha: 0.9),
          cardColor.withValues(alpha: 0.7),
        ],
      ).createShader(rect.outerRect);
    canvas.drawRRect(rect, gradientPaint);

    // Border
    final borderPaint = Paint()
      ..color = (card.isSelected || card.isWrong)
          ? cardColor
          : cardColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (card.isSelected || card.isWrong) ? 3 : 1;
    canvas.drawRRect(rect, borderPaint);

    // Label text
    _drawText(
      canvas,
      card.isFront ? 'Từ' : 'Nghĩa',
      Offset(
        card.x + MatchGameHelper.cardWidth / 2,
        card.y + 12,
      ),
      10,
      AppColors.textPrimary.withValues(alpha: 0.7),
    );

    // Content text
    _drawText(
      canvas,
      card.content,
      Offset(
        card.x + MatchGameHelper.cardWidth / 2,
        card.y + MatchGameHelper.cardHeight / 2 + 5,
      ),
      14,
      AppColors.textPrimary,
      fontWeight: FontWeight.bold,
      maxWidth: MatchGameHelper.cardWidth - 16,
    );

    // Matched indicator
    if (card.isMatched) {
      final iconPaint = Paint()..color = AppColors.textPrimary;
      canvas.drawCircle(
        Offset(
          card.x + MatchGameHelper.cardWidth / 2,
          card.y + MatchGameHelper.cardHeight - 12,
        ),
        8,
        iconPaint,
      );
    }
  }

  Color _getCardColor(FallingCardModel card) {
    if (card.isWrong) return AppColors.error;
    if (card.isMatched) return AppColors.success;
    if (card.isSelected) return AppColors.warning;
    return card.isFront ? AppColors.info : AppColors.success;
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize,
    Color color, {
    FontWeight fontWeight = FontWeight.normal,
    double? maxWidth,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '...',
    );

    textPainter.layout(maxWidth: maxWidth ?? double.infinity);
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant FallingCardsPainter oldDelegate) => true;
}
