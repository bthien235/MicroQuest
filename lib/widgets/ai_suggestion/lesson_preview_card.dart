import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/suggested_lesson_model.dart';
import 'package:microquest/models/suggested_card_model.dart';
import 'package:microquest/widgets/ai_suggestion/flashcard_preview_list.dart';

/// Widget hiển thị lesson được gợi ý với khả năng expand xem flashcards
/// Requirements: 4.3, 4.4, 5.4
class LessonPreviewCard extends StatefulWidget {
  final SuggestedLesson lesson;
  final int index;
  final VoidCallback? onRemove;
  final Function(SuggestedLesson)? onLessonUpdated;

  const LessonPreviewCard({
    super.key,
    required this.lesson,
    required this.index,
    this.onRemove,
    this.onLessonUpdated,
  });

  @override
  State<LessonPreviewCard> createState() => _LessonPreviewCardState();
}

class _LessonPreviewCardState extends State<LessonPreviewCard> {
  bool _isExpanded = false;

  void _toggleExpand() {
    // Only allow expand for new lessons (to view/edit flashcards)
    if (!widget.lesson.isExisting) {
      setState(() {
        _isExpanded = !_isExpanded;
      });
    }
  }

  void _onCardUpdated(int cardIndex, SuggestedCard updatedCard) {
    final updatedCards = List<SuggestedCard>.from(widget.lesson.cards);
    updatedCards[cardIndex] = updatedCard;
    final updatedLesson = widget.lesson.copyWith(cards: updatedCards);
    widget.onLessonUpdated?.call(updatedLesson);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(
          color: widget.lesson.isExisting
              ? AppColors.success.withValues(alpha: 0.5)
              : AppColors.primary.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          // Main content
          InkWell(
            onTap: _toggleExpand,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppDimensions.spaceSmall),
                  _buildDescription(),
                  const SizedBox(height: AppDimensions.spaceSmall),
                  _buildStats(),
                ],
              ),
            ),
          ),
          
          // Expanded flashcard list (only for new lessons)
          if (_isExpanded && !widget.lesson.isExisting) ...[
            const Divider(color: AppColors.borderLight, height: 1),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              child: FlashcardPreviewList(
                cards: widget.lesson.cards,
                editable: true,
                onCardUpdated: _onCardUpdated,
              ),
            ),
          ],
        ],
      ),
    );
  }


  Widget _buildHeader() {
    return Row(
      children: [
        // Icon
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingSmall),
          decoration: BoxDecoration(
            color: widget.lesson.isExisting
                ? AppColors.success.withValues(alpha: 0.2)
                : AppColors.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          ),
          child: Icon(
            widget.lesson.isExisting ? Icons.link : Icons.add_circle_outline,
            color: widget.lesson.isExisting ? AppColors.success : AppColors.primary,
            size: AppDimensions.iconMedium,
          ),
        ),
        const SizedBox(width: AppDimensions.spaceSmall),
        
        // Title and status
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.lesson.title,
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppDimensions.spaceXSmall),
              _buildStatusBadge(),
            ],
          ),
        ),
        
        // Actions
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Expand button (only for new lessons)
            if (!widget.lesson.isExisting)
              IconButton(
                onPressed: _toggleExpand,
                icon: Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.textSecondary,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: _isExpanded ? 'Thu gọn' : 'Xem flashcards',
              ),
            const SizedBox(width: AppDimensions.spaceSmall),
            // Remove button
            if (widget.onRemove != null)
              IconButton(
                onPressed: widget.onRemove,
                icon: const Icon(
                  Icons.close,
                  color: AppColors.error,
                  size: AppDimensions.iconMedium,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Xóa lesson',
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: widget.lesson.isExisting
            ? AppColors.success.withValues(alpha: 0.2)
            : AppColors.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppDimensions.chipRadius),
      ),
      child: Text(
        widget.lesson.isExisting
            ? 'Có sẵn (${widget.lesson.matchScore.toInt()}%)'
            : 'Tạo mới',
        style: AppTextStyles.textXSmall.copyWith(
          color: widget.lesson.isExisting ? AppColors.success : AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Text(
      widget.lesson.description,
      style: AppTextStyles.body2.copyWith(
        color: AppColors.textSecondary,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        _buildStatChip(
          Icons.style_outlined,
          '${widget.lesson.cardCount} thẻ',
        ),
        if (!widget.lesson.isExisting) ...[
          const SizedBox(width: AppDimensions.spaceSmall),
          _buildStatChip(
            Icons.touch_app_outlined,
            'Nhấn để xem/sửa',
          ),
        ],
      ],
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: AppDimensions.iconSmall),
          const SizedBox(width: AppDimensions.spaceXSmall),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.textSmall.copyWith(
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
