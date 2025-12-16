import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/widgets/dialogs/unified_join_dialog.dart';

/// Widget hiển thị lời chào và icon quét mã
class HomeGreetingSection extends StatelessWidget {
  const HomeGreetingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Xin chào!',
              style: AppTextStyles.heading1.copyWith(fontSize: 28),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          _buildScanButton(context),
        ],
      ),
    );
  }

  Widget _buildScanButton(BuildContext context) {
    return InkWell(
      onTap: () => _showScanDialog(context),
      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          border: Border.all(color: AppColors.borderLight, width: 1),
        ),
        child: const Icon(
          Icons.qr_code_scanner,
          color: AppColors.textSecondary,
          size: 24,
        ),
      ),
    );
  }

  Future<void> _showScanDialog(BuildContext context) async {
    final result = await showDialog<UnifiedJoinResult>(
      context: context,
      builder: (context) => const UnifiedJoinDialog(initialTabIndex: 1),
    );

    if (result != null && context.mounted) {
      Color backgroundColor;
      switch (result.type) {
        case UnifiedJoinResultType.success:
          backgroundColor = AppColors.success;
          break;
        case UnifiedJoinResultType.error:
          backgroundColor = AppColors.error;
          break;
        case UnifiedJoinResultType.warning:
          backgroundColor = AppColors.warning;
          break;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: backgroundColor,
        ),
      );
    }
  }
}
