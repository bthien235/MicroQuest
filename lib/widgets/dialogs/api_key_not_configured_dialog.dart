import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// Dialog shown when Gemini API key is not configured
/// Shared between create class and create studyset screens
class ApiKeyNotConfiguredDialog extends StatelessWidget {
  const ApiKeyNotConfiguredDialog({super.key});

  /// Show the dialog
  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const ApiKeyNotConfiguredDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: const Text('Chưa cấu hình API', style: AppTextStyles.heading3),
      content: const Text(
        'Tính năng AI cần cấu hình Gemini API key. Vui lòng liên hệ quản trị viên để được hỗ trợ.',
        style: AppTextStyles.body2,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
      ],
    );
  }
}
