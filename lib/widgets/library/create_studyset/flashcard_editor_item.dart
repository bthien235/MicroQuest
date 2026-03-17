import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import 'flashcard_item_model.dart';

/// Widget for editing a single flashcard in the studyset
class FlashcardEditorItem extends StatelessWidget {
  final FlashCardItem card;
  final int index;
  final VoidCallback onDelete;
  final VoidCallback onPickImage;
  final VoidCallback onPreviewImage;

  const FlashcardEditorItem({
    super.key,
    required this.card,
    required this.index,
    required this.onDelete,
    required this.onPickImage,
    required this.onPreviewImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey(card.id),
      margin: const EdgeInsets.only(bottom: AppDimensions.marginSmall),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDragIndicator(),
            const SizedBox(width: AppDimensions.spaceSmall),
            Expanded(child: _buildCardContent()),
            const SizedBox(width: AppDimensions.spaceSmall),
            _buildDeleteButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildDragIndicator() {
    return Column(
      children: [
        const Icon(
          Icons.drag_indicator,
          color: AppColors.textHint,
          size: AppDimensions.iconDefault,
        ),
        const SizedBox(height: AppDimensions.paddingXSmall),
        Text(
          '${index + 1}',
          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildCardContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildFrontField()),
            const SizedBox(width: AppDimensions.spaceDefault),
            Expanded(child: _buildBackField()),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        _buildActionButtons(),
      ],
    );
  }

  Widget _buildFrontField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mặt trước',
          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        TextField(
          controller: card.frontController,
          style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold),
          decoration: const InputDecoration(
            hintText: 'Nhập từ',
            hintStyle: AppTextStyles.hint,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
          maxLines: null,
        ),
      ],
    );
  }

  Widget _buildBackField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mặt sau',
          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        TextField(
          controller: card.backController,
          style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold),
          decoration: const InputDecoration(
            hintText: 'Nhập nghĩa',
            hintStyle: AppTextStyles.hint,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
          maxLines: null,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        _buildIconButton(Icons.image_outlined, onPickImage),
        if (card.hasImage) ...[
          const SizedBox(width: AppDimensions.spaceSmall),
          _buildIconButton(Icons.visibility, onPreviewImage),
        ],
      ],
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingSmall),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
        child: Icon(
          icon,
          color: onTap == null ? AppColors.textHint : AppColors.textSecondary,
          size: AppDimensions.iconSmall,
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return IconButton(
      onPressed: onDelete,
      icon: const Icon(
        Icons.delete_outline,
        color: AppColors.error,
        size: AppDimensions.iconMedium,
      ),
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      constraints: const BoxConstraints(),
    );
  }
}
