import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import 'flashcard_item_model.dart';

/// Dialog for previewing and managing flashcard image
class ImagePreviewDialog extends StatelessWidget {
  final FlashCardItem card;
  final VoidCallback onChangeImage;
  final VoidCallback onDeleteImage;

  const ImagePreviewDialog({
    super.key,
    required this.card,
    required this.onChangeImage,
    required this.onDeleteImage,
  });

  /// Show the dialog
  static Future<void> show(
    BuildContext context, {
    required FlashCardItem card,
    required VoidCallback onChangeImage,
    required VoidCallback onDeleteImage,
  }) {
    return showDialog(
      context: context,
      builder: (dialogContext) => ImagePreviewDialog(
        card: card,
        onChangeImage: () {
          Navigator.pop(dialogContext);
          onChangeImage();
        },
        onDeleteImage: () {
          onDeleteImage();
          Navigator.pop(dialogContext);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            const SizedBox(height: AppDimensions.spaceDefault),
            _buildImagePreview(),
            const SizedBox(height: AppDimensions.spaceDefault),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Xem ảnh', style: AppTextStyles.heading3),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      child: _buildImageWidget(),
    );
  }

  Widget _buildImageWidget() {
    if (card.localImageBytes != null) {
      return Image.memory(
        card.localImageBytes!,
        width: double.infinity,
        height: AppDimensions.imagePreviewHeight,
        fit: BoxFit.contain,
      );
    } else if (card.imageUrl != null) {
      return CachedNetworkImage(
        imageUrl: card.imageUrl!,
        width: double.infinity,
        height: AppDimensions.imagePreviewHeight,
        fit: BoxFit.contain,
        placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
        errorWidget: (_, __, ___) => Container(
          height: AppDimensions.imagePreviewHeight,
          color: AppColors.primaryBackground,
          child: const Center(child: Icon(Icons.broken_image, size: AppDimensions.iconXLarge)),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        TextButton.icon(
          onPressed: onChangeImage,
          icon: const Icon(Icons.refresh, color: AppColors.primary),
          label: Text(
            'Đổi ảnh',
            style: AppTextStyles.body2.copyWith(color: AppColors.primary),
          ),
        ),
        TextButton.icon(
          onPressed: onDeleteImage,
          icon: const Icon(Icons.delete_outline, color: AppColors.error),
          label: Text(
            'Xóa ảnh',
            style: AppTextStyles.body2.copyWith(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}
