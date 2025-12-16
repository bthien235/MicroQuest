import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget thẻ flashcard với animation flip
class FlashcardCardWidget extends StatelessWidget {
  final CardModel card;
  final bool showBack;
  final double flipProgress;
  final double dragOffset;
  final bool? swipeDirection; // true = right, false = left, null = none
  final bool isSpeaking;
  final VoidCallback onFlip;
  final VoidCallback onSpeak;

  const FlashcardCardWidget({
    super.key,
    required this.card,
    required this.showBack,
    required this.flipProgress,
    required this.dragOffset,
    this.swipeDirection,
    required this.isSpeaking,
    required this.onFlip,
    required this.onSpeak,
  });

  bool get hasImage => card.imageURL != null && card.imageURL!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final angle = flipProgress * math.pi;
    final isFront = angle < math.pi / 2;

    // Tính góc xoay dựa trên drag offset
    final rotationAngle = dragOffset / 1000;

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..translate(dragOffset, 0)
        ..rotateZ(rotationAngle),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001) // Perspective
          ..rotateY(angle),
        child: isFront
            ? _buildCardFace(
                text: card.front,
                label: 'Từ vựng',
                gradientColors: [
                  AppColors.gradientBlueStart,
                  AppColors.gradientBlueEnd,
                ],
                shadowColor: AppColors.primary,
                showImage: true,
              )
            : Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateY(math.pi),
                child: _buildCardFace(
                  text: card.back,
                  label: 'Nghĩa',
                  gradientColors: [
                    AppColors.gradientPurpleStart,
                    AppColors.gradientPurpleEnd,
                  ],
                  shadowColor: AppColors.gradientPurpleStart,
                  showImage: false,
                ),
              ),
      ),
    );
  }

  Widget _buildCardFace({
    required String text,
    required String label,
    required List<Color> gradientColors,
    required Color shadowColor,
    bool showImage = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Nội dung chính
          Center(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Hiển thị hình ảnh nếu có
                  if (showImage && hasImage) ...[
                    _buildCardImage(),
                    const SizedBox(height: AppDimensions.paddingMedium),
                  ],
                  // Hiển thị text
                  Text(
                    text,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: hasImage && showImage ? 28 : 36,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: hasImage && showImage ? 2 : 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppDimensions.paddingMedium),
                  // Label
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingMedium,
                      vertical: AppDimensions.paddingSmall,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.overlayLight,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusCircular),
                    ),
                    child: Text(
                      label,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Icon flip ở góc dưới phải
          Positioned(
            bottom: AppDimensions.spaceLarge,
            right: AppDimensions.spaceLarge,
            child: GestureDetector(
              onTap: onFlip,
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                decoration: BoxDecoration(
                  color: AppColors.overlayLight,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                ),
                child: const Icon(
                  Icons.flip,
                  color: AppColors.textPrimary,
                  size: AppDimensions.iconDefault,
                ),
              ),
            ),
          ),
          // Nút phát âm ở góc dưới trái
          Positioned(
            bottom: AppDimensions.spaceLarge,
            left: AppDimensions.spaceLarge,
            child: GestureDetector(
              onTap: onSpeak,
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                decoration: BoxDecoration(
                  color: isSpeaking
                      ? AppColors.primary.withValues(alpha: 0.5)
                      : AppColors.overlayLight,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                ),
                child: Icon(
                  isSpeaking ? Icons.stop : Icons.volume_up,
                  color: AppColors.textPrimary,
                  size: AppDimensions.iconDefault,
                ),
              ),
            ),
          ),
          // Swipe overlay khi vuốt
          if (swipeDirection != null)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: swipeDirection == true
                      ? AppColors.success.withValues(alpha: 0.3)
                      : AppColors.error.withValues(alpha: 0.3),
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusXLarge),
                ),
                child: Center(
                  child: Icon(
                    swipeDirection == true ? Icons.check_circle : Icons.cancel,
                    color: AppColors.textPrimary,
                    size: AppDimensions.iconHuge,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCardImage() {
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowDark.withValues(alpha: 0.3),
            blurRadius: AppDimensions.paddingSmall,
            offset: const Offset(0, AppDimensions.paddingXSmall),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: CachedNetworkImage(
          imageUrl: card.imageURL!,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: AppColors.overlayLight,
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: AppColors.overlayLight,
            child: const Icon(
              Icons.image_not_supported,
              color: AppColors.textSecondary,
              size: AppDimensions.iconLarge,
            ),
          ),
        ),
      ),
    );
  }
}
