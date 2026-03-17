import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/suggested_card_model.dart';

/// Widget hiển thị danh sách flashcard với khả năng chỉnh sửa inline
/// Requirements: 4.4
class FlashcardPreviewList extends StatelessWidget {
  final List<SuggestedCard> cards;
  final bool editable;
  final Function(int index, SuggestedCard updatedCard)? onCardUpdated;

  const FlashcardPreviewList({
    super.key,
    required this.cards,
    this.editable = false,
    this.onCardUpdated,
  });

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppDimensions.paddingMedium),
          child: Text(
            'Không có flashcard nào',
            style: AppTextStyles.body2,
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        return _FlashcardPreviewItem(
          card: cards[index],
          index: index,
          editable: editable,
          onUpdated: onCardUpdated != null
              ? (updated) => onCardUpdated!(index, updated)
              : null,
        );
      },
    );
  }
}

class _FlashcardPreviewItem extends StatefulWidget {
  final SuggestedCard card;
  final int index;
  final bool editable;
  final Function(SuggestedCard)? onUpdated;

  const _FlashcardPreviewItem({
    required this.card,
    required this.index,
    required this.editable,
    this.onUpdated,
  });

  @override
  State<_FlashcardPreviewItem> createState() => _FlashcardPreviewItemState();
}


class _FlashcardPreviewItemState extends State<_FlashcardPreviewItem> {
  late TextEditingController _frontController;
  late TextEditingController _backController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _frontController = TextEditingController(text: widget.card.front);
    _backController = TextEditingController(text: widget.card.back);
  }

  @override
  void didUpdateWidget(covariant _FlashcardPreviewItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.card != widget.card) {
      _frontController.text = widget.card.front;
      _backController.text = widget.card.back;
    }
  }

  @override
  void dispose() {
    _frontController.dispose();
    _backController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    if (_isEditing) {
      // Save changes
      final updated = widget.card.copyWith(
        front: _frontController.text.trim(),
        back: _backController.text.trim(),
      );
      widget.onUpdated?.call(updated);
    }
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: _isEditing ? AppColors.primary : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with card number and edit button
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingSmall,
                  vertical: AppDimensions.paddingXSmall,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                ),
                child: Text(
                  'Thẻ ${widget.index + 1}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              if (widget.editable)
                IconButton(
                  onPressed: _toggleEdit,
                  icon: Icon(
                    _isEditing ? Icons.check : Icons.edit,
                    size: AppDimensions.iconSmall,
                    color: _isEditing ? AppColors.success : AppColors.textSecondary,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSmall),
          
          // Front (Term)
          _buildField(
            label: 'Mặt trước',
            controller: _frontController,
            isEditing: _isEditing,
            value: widget.card.front,
          ),
          const SizedBox(height: AppDimensions.spaceSmall),
          
          // Back (Definition)
          _buildField(
            label: 'Mặt sau',
            controller: _backController,
            isEditing: _isEditing,
            value: widget.card.back,
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required bool isEditing,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textHint,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceXSmall),
        if (isEditing)
          TextFormField(
            controller: controller,
            style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingSmall,
                vertical: AppDimensions.paddingSmall,
              ),
              filled: true,
              fillColor: AppColors.inputBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          )
        else
          Text(
            value,
            style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
          ),
      ],
    );
  }
}
