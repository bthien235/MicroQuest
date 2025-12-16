import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/models/ai_suggestion_result_model.dart';
import 'package:microquest/models/suggested_lesson_model.dart';
import 'package:microquest/providers/ai_suggestion_provider.dart';
import 'package:microquest/widgets/ai_suggestion/lesson_preview_card.dart';

/// Dialog hiển thị kết quả gợi ý AI với khả năng chỉnh sửa
/// Requirements: 4.1, 4.2, 4.3, 4.5
class AISuggestionDialog extends StatefulWidget {
  final AISuggestionResult suggestion;
  final Function(AISuggestionResult) onApply;

  const AISuggestionDialog({
    super.key,
    required this.suggestion,
    required this.onApply,
  });

  /// Show dialog và trả về kết quả đã chỉnh sửa (nếu apply) hoặc null (nếu cancel)
  static Future<AISuggestionResult?> show(
    BuildContext context, {
    required AISuggestionResult suggestion,
  }) {
    return showDialog<AISuggestionResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AISuggestionDialog(
        suggestion: suggestion,
        onApply: (result) => Navigator.pop(context, result),
      ),
    );
  }

  @override
  State<AISuggestionDialog> createState() => _AISuggestionDialogState();
}

class _AISuggestionDialogState extends State<AISuggestionDialog> {
  late TextEditingController _classNameController;
  late TextEditingController _descriptionController;
  late AISuggestionResult _currentSuggestion;

  @override
  void initState() {
    super.initState();
    _currentSuggestion = widget.suggestion;
    _classNameController = TextEditingController(
      text: widget.suggestion.suggestedClassName,
    );
    _descriptionController = TextEditingController(
      text: widget.suggestion.suggestedDescription,
    );
  }

  @override
  void dispose() {
    _classNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }


  void _updateClassName(String value) {
    setState(() {
      _currentSuggestion = _currentSuggestion.copyWith(
        suggestedClassName: value,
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

  void _removeLesson(int index) {
    setState(() {
      final lessons = List<SuggestedLesson>.from(
        _currentSuggestion.suggestedLessons,
      );
      lessons.removeAt(index);
      _currentSuggestion = _currentSuggestion.copyWith(
        suggestedLessons: lessons,
      );
    });
  }

  void _updateLesson(int index, SuggestedLesson updatedLesson) {
    setState(() {
      final lessons = List<SuggestedLesson>.from(
        _currentSuggestion.suggestedLessons,
      );
      lessons[index] = updatedLesson;
      _currentSuggestion = _currentSuggestion.copyWith(
        suggestedLessons: lessons,
      );
    });
  }

  void _onApply() {
    // Update with latest text field values
    final finalResult = _currentSuggestion.copyWith(
      suggestedClassName: _classNameController.text.trim(),
      suggestedDescription: _descriptionController.text.trim(),
    );
    
    // Update provider state
    context.read<AISuggestionProvider>().updateSuggestion(finalResult);
    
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
        constraints: BoxConstraints(
          maxHeight: dialogMaxHeight,
        ),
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
                    _buildClassNameField(),
                    const SizedBox(height: AppDimensions.spaceDefault),
                    _buildDescriptionField(),
                    const SizedBox(height: AppDimensions.spaceLarge),
                    _buildLessonsSection(),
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
            child: const Icon(
              Icons.auto_awesome,
              color: AppColors.primary,
              size: AppDimensions.iconDefault,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gợi ý từ AI',
                  style: AppTextStyles.heading3,
                ),
                Text(
                  'Xem trước và chỉnh sửa trước khi áp dụng',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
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


  Widget _buildClassNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.class_, color: AppColors.primary, size: AppDimensions.iconSmall),
            const SizedBox(width: AppDimensions.spaceSmall),
            Flexible(
              child: Text(
                'Tên lớp học',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        TextFormField(
          controller: _classNameController,
          onChanged: _updateClassName,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Nhập tên lớp học',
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
              child: Text(
                'Mô tả',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        TextFormField(
          controller: _descriptionController,
          onChanged: _updateDescription,
          maxLines: 3,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Nhập mô tả lớp học',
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

  Widget _buildLessonsSection() {
    final lessons = _currentSuggestion.suggestedLessons;
    final existingCount = lessons.where((l) => l.isExisting).length;
    final newCount = lessons.where((l) => !l.isExisting).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.library_books, color: AppColors.primary, size: AppDimensions.iconSmall),
            const SizedBox(width: AppDimensions.spaceSmall),
            Flexible(
              child: Text(
                'Lessons được gợi ý',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
            _buildLessonCountBadge(existingCount, newCount),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        
        if (lessons.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: const Center(
              child: Text(
                'Không có lesson nào được gợi ý',
                style: AppTextStyles.body2,
              ),
            ),
          )
        else
          ...lessons.asMap().entries.map((entry) {
            return LessonPreviewCard(
              lesson: entry.value,
              index: entry.key,
              onRemove: () => _removeLesson(entry.key),
              onLessonUpdated: (updated) => _updateLesson(entry.key, updated),
            );
          }),
      ],
    );
  }

  Widget _buildLessonCountBadge(int existingCount, int newCount) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (existingCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingSmall,
              vertical: AppDimensions.paddingXSmall,
            ),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: Text(
              '$existingCount có sẵn',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (existingCount > 0 && newCount > 0)
          const SizedBox(width: AppDimensions.spaceSmall),
        if (newCount > 0)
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
              '$newCount mới',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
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
              child: const Text(
                'Áp dụng',
                style: AppTextStyles.buttonSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
