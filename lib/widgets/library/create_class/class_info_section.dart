import 'package:flutter/material.dart';
import 'package:microquest/widgets/forms/app_text_field.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Section thông tin lớp học (tên, mô tả)
class ClassInfoSection extends StatelessWidget {
  final TextEditingController classNameController;
  final TextEditingController descriptionController;
  final Widget? aiButtonsWidget;

  const ClassInfoSection({
    super.key,
    required this.classNameController,
    required this.descriptionController,
    this.aiButtonsWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin lớp học',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: classNameController,
            labelText: 'Tên lớp học',
            hintText: 'Ví dụ: Tiếng Anh Giao Tiếp K12',
            validator: _validateClassName,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: descriptionController,
            labelText: 'Mô tả (tùy chọn)',
            hintText: 'Mô tả ngắn gọn về lớp học...',
            maxLines: 3,
          ),
          if (aiButtonsWidget != null) ...[
            const SizedBox(height: 20),
            aiButtonsWidget!,
          ],
        ],
      ),
    );
  }

  String? _validateClassName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tên lớp học';
    }
    return null;
  }
}
