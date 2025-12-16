import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../forms/app_text_field.dart';

/// Unified content info section for both class and studyset creation
/// Contains title, description inputs and optional AI buttons
class ContentInfoSection extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final String sectionTitle;
  final String titleLabel;
  final String titleHint;
  final String descriptionLabel;
  final String descriptionHint;
  final String? Function(String?)? titleValidator;
  final Widget? aiButtonsWidget;
  final bool showCard;

  const ContentInfoSection({
    super.key,
    required this.titleController,
    required this.descriptionController,
    this.sectionTitle = 'Thông tin',
    this.titleLabel = 'Tiêu đề',
    this.titleHint = 'Nhập tiêu đề...',
    this.descriptionLabel = 'Mô tả (tùy chọn)',
    this.descriptionHint = 'Nhập mô tả...',
    this.titleValidator,
    this.aiButtonsWidget,
    this.showCard = true,
  });

  /// Factory for class creation
  factory ContentInfoSection.forClass({
    required TextEditingController classNameController,
    required TextEditingController descriptionController,
    Widget? aiButtonsWidget,
  }) {
    return ContentInfoSection(
      titleController: classNameController,
      descriptionController: descriptionController,
      sectionTitle: 'Thông tin lớp học',
      titleLabel: 'Tên lớp học',
      titleHint: 'Ví dụ: Tiếng Anh Giao Tiếp K12',
      descriptionLabel: 'Mô tả (tùy chọn)',
      descriptionHint: 'Mô tả ngắn gọn về lớp học...',
      titleValidator: _validateRequired('Vui lòng nhập tên lớp học'),
      aiButtonsWidget: aiButtonsWidget,
      showCard: true,
    );
  }

  /// Factory for studyset creation
  factory ContentInfoSection.forStudyset({
    required TextEditingController titleController,
    required TextEditingController descriptionController,
    Widget? aiButtonsWidget,
  }) {
    return ContentInfoSection(
      titleController: titleController,
      descriptionController: descriptionController,
      sectionTitle: 'Thông tin bộ thẻ',
      titleLabel: 'Tiêu đề bộ thẻ',
      titleHint: 'Nhập tiêu đề bộ thẻ',
      descriptionLabel: 'Mô tả (tùy chọn)',
      descriptionHint: 'Nhập mô tả nội dung (không bắt buộc)',
      titleValidator: _validateRequired('Vui lòng nhập tiêu đề bộ thẻ'),
      aiButtonsWidget: aiButtonsWidget,
      showCard: false,
    );
  }

  static String? Function(String?) _validateRequired(String message) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return message;
      }
      return null;
    };
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showCard) ...[
          Text(sectionTitle, style: AppTextStyles.heading2),
          const SizedBox(height: AppDimensions.spaceLarge),
        ],
        AppTextField(
          controller: titleController,
          labelText: titleLabel,
          hintText: titleHint,
          validator: titleValidator,
        ),
        const SizedBox(height: AppDimensions.spaceDefault),
        AppTextField(
          controller: descriptionController,
          labelText: descriptionLabel,
          hintText: descriptionHint,
          maxLines: 3,
        ),
        if (aiButtonsWidget != null) ...[
          const SizedBox(height: AppDimensions.spaceLarge),
          aiButtonsWidget!,
        ],
      ],
    );

    if (showCard) {
      return Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: content,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      child: content,
    );
  }
}
