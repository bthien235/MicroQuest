import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/lesson_suggestion_result_model.dart';
import 'package:microquest/models/suggested_card_model.dart';
import 'package:microquest/providers/ai_suggestion_provider.dart';

/// Dialog hiển thị kết quả gợi ý AI cho lesson/study set
class LessonAISuggestionDialog extends StatefulWidget {
  final LessonSuggestionResult suggestion;
  final Function(LessonSuggestionResult) onApply;

  const LessonAISuggestionDialog({
    super.key,
    required this.suggestion,
    required this.onApply,
  });

  /// Show dialog và trả về kết quả đã chỉnh sửa (nếu apply) hoặc null (nếu cancel)
  static Future<LessonSuggestionResult?> show(
    BuildContext context, {
    required LessonSuggestionResult suggestion,
  }) {
    return showDialog<LessonSuggestionResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => LessonAISuggestionDialog(
        suggestion: suggestion,
        onApply: (result) => Navigator.pop(context, result),
      ),
    );
  }

  @override
  State<LessonAISuggestionDialog> createState() => _LessonAISuggestionDialogState();
}

class _LessonAISuggestionDialogState extends State<LessonAISuggestionDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late LessonSuggestionResult _currentSuggestion;

  @override
  void initState() {
    super.initState();
    _currentSuggestion = widget.suggestion;
    _titleController = TextEditingController(
      text: widget.suggestion.suggestedTitle,
    );
    _descriptionController = TextEditingController(
      text: widget.suggestion.suggestedDescription,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _updateTitle(String value) {
    setState(() {
      _currentSuggestion = _currentSuggestion.copyWith(
        suggestedTitle: value,
      );
    });
  }

  void _updateDescription(String value) {
    setState(() {
      _currentSuggestion = _currentSuggestion.copyWith(
        suggestedDescription: value,
      );
    });
  }

  void _removeCard(int index) {
    setState(() {
      final cards = List<SuggestedCard>.from(_currentSuggestion.suggestedCards);
      cards.removeAt(index);
      _currentSuggestion = _currentSuggestion.copyWith(suggestedCards: cards);
    });
  }

  void _updateCard(int index, SuggestedCard updatedCard) {
    setState(() {
      final cards = List<SuggestedCard>.from(_currentSuggestion.suggestedCards);
      cards[index] = updatedCard;
      _currentSuggestion = _currentSuggestion.copyWith(suggestedCards: cards);
    });
  }

  void _onApply() {
    final finalResult = _currentSuggestion.copyWith(
      suggestedTitle: _titleController.text.trim(),
      suggestedDescription: _descriptionController.text.trim(),
    );
    
    context.read<AISuggestionProvider>().updateLessonSuggestion(finalResult);
    widget.onApply(finalResult);
  }

  void _onCancel() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.9).clamp(280.0, 500.0);
    final dialogMaxHeight = (screenSize.height * 0.85).clamp(400.0, 700.0);

    return Dialog(
      backgroundColor: AppColors.primaryBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: dialogMaxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleField(),
                    const SizedBox(height: AppDimensions.spaceDefault),
                    _buildDescriptionField(),
                    const SizedBox(height: AppDimensions.spaceLarge),
                    _buildCardsSection(),
                  ],
                ),
              ),
            ),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radiusLarge),
          topRight: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingSmall),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: const Icon(Icons.auto_awesome, color: AppColors.primary, size: AppDimensions.iconDefault),
          ),
          const SizedBox(width: AppDimensions.spaceSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Gợi ý Flashcard từ AI', style: AppTextStyles.heading3),
                Text(
                  'Xem trước và chỉnh sửa trước khi áp dụng',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _onCancel,
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.style, color: AppColors.primary, size: AppDimensions.iconSmall),
            const SizedBox(width: AppDimensions.spaceSmall),
            Flexible(
              child: Text('Tiêu đề bộ thẻ', style: AppTextStyles.label.copyWith(color: AppColors.textPrimary)),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        TextFormField(
          controller: _titleController,
          onChanged: _updateTitle,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Nhập tiêu đề bộ thẻ',
            hintStyle: AppTextStyles.hint,
            filled: true,
            fillColor: AppColors.inputBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMedium,
              vertical: AppDimensions.paddingSmall,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.description, color: AppColors.primary, size: AppDimensions.iconSmall),
            const SizedBox(width: AppDimensions.spaceSmall),
            Flexible(
              child: Text('Mô tả', style: AppTextStyles.label.copyWith(color: AppColors.textPrimary)),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        TextFormField(
          controller: _descriptionController,
          onChanged: _updateDescription,
          maxLines: 2,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Nhập mô tả bộ thẻ',
            hintStyle: AppTextStyles.hint,
            filled: true,
            fillColor: AppColors.inputBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMedium,
              vertical: AppDimensions.paddingSmall,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardsSection() {
    final cards = _currentSuggestion.suggestedCards;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.credit_card, color: AppColors.primary, size: AppDimensions.iconSmall),
            const SizedBox(width: AppDimensions.spaceSmall),
            Flexible(
              child: Text('Flashcards', style: AppTextStyles.label.copyWith(color: AppColors.textPrimary)),
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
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
                '${cards.length} thẻ',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        if (cards.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: const Center(
              child: Text('Không có flashcard nào được gợi ý', style: AppTextStyles.body2),
            ),
          )
        else
          ...cards.asMap().entries.map((entry) {
            return _FlashcardPreviewItem(
              card: entry.value,
              index: entry.key,
              onRemove: () => _removeCard(entry.key),
              onCardUpdated: (updated) => _updateCard(entry.key, updated),
            );
          }),
      ],
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppDimensions.radiusLarge),
          bottomRight: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _onCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.borderLight),
                padding: const EdgeInsets.symmetric(vertical: AppDimensions.buttonPaddingVertical),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                ),
              ),
              child: const Text('Hủy'),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceDefault),
          Expanded(
            child: ElevatedButton(
              onPressed: _onApply,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: AppDimensions.buttonPaddingVertical),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                ),
              ),
              child: const Text('Áp dụng', style: AppTextStyles.buttonSmall),
            ),
          ),
        ],
      ),
    );
  }
}


/// Widget hiển thị preview một flashcard với khả năng chỉnh sửa
class _FlashcardPreviewItem extends StatefulWidget {
  final SuggestedCard card;
  final int index;
  final VoidCallback onRemove;
  final Function(SuggestedCard) onCardUpdated;

  const _FlashcardPreviewItem({
    required this.card,
    required this.index,
    required this.onRemove,
    required this.onCardUpdated,
  });

  @override
  State<_FlashcardPreviewItem> createState() => _FlashcardPreviewItemState();
}

class _FlashcardPreviewItemState extends State<_FlashcardPreviewItem> {
  bool _isExpanded = false;
  late TextEditingController _frontController;
  late TextEditingController _backController;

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

  void _saveChanges() {
    widget.onCardUpdated(SuggestedCard(
      front: _frontController.text.trim(),
      back: _backController.text.trim(),
    ));
    setState(() => _isExpanded = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceSmall),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Header row
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              child: Row(
                children: [
                  Container(
                    width: AppDimensions.answerIndicatorSize,
                    height: AppDimensions.answerIndicatorSize,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.index + 1}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.card.front,
                          style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppDimensions.spaceXSmall),
                        Text(
                          widget.card.back,
                          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppDimensions.spaceXSmall),
                  IconButton(
                    onPressed: widget.onRemove,
                    icon: const Icon(Icons.delete_outline, color: AppColors.error, size: AppDimensions.iconMedium),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
          // Expanded edit section
          if (_isExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingMedium,
                0,
                AppDimensions.paddingMedium,
                AppDimensions.paddingMedium,
              ),
              child: Column(
                children: [
                  const Divider(color: AppColors.borderLight),
                  const SizedBox(height: AppDimensions.spaceSmall),
                  TextField(
                    controller: _frontController,
                    style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Mặt trước',
                      labelStyle: AppTextStyles.caption,
                      filled: true,
                      fillColor: AppColors.inputBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(AppDimensions.paddingSmall),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppDimensions.spaceSmall),
                  TextField(
                    controller: _backController,
                    style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Mặt sau',
                      labelStyle: AppTextStyles.caption,
                      filled: true,
                      fillColor: AppColors.inputBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(AppDimensions.paddingSmall),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppDimensions.spaceSmall),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _saveChanges,
                      icon: const Icon(Icons.check, size: AppDimensions.iconSmall),
                      label: const Text('Lưu'),
                      style: TextButton.styleFrom(foregroundColor: AppColors.success),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
