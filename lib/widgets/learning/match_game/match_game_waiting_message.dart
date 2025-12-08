import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';

/// Widget hiển thị thông báo chờ khi chưa có thẻ
class MatchGameWaitingMessage extends StatelessWidget {
  const MatchGameWaitingMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        decoration: BoxDecoration(
          color: AppColors.cardBackground.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app, color: AppColors.info, size: 48),
            SizedBox(height: AppDimensions.spaceDefault),
            Text('Nhấn 2 thẻ cùng cặp để ghép!', style: AppTextStyles.body1),
          ],
        ),
      ),
    );
  }
}
