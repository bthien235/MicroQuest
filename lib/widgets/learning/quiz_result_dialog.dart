import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Dialog hiển thị kết quả sau khi hoàn thành quiz
class QuizResultDialog extends StatelessWidget {
  final int correctCount;
  final int totalCount;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const QuizResultDialog({
    super.key,
    required this.correctCount,
    required this.totalCount,
    required this.onRetry,
    required this.onExit,
  });

  /// Tính điểm phần trăm
  int get scorePercent => ((correctCount / totalCount) * 100).round();

  /// Lấy thông báo dựa trên điểm
  String get resultMessage {
    if (scorePercent >= 90) return 'Xuất sắc!';
    if (scorePercent >= 70) return 'Tốt lắm!';
    if (scorePercent >= 50) return 'Khá tốt!';
    return 'Cần cố gắng hơn!';
  }

  /// Lấy icon dựa trên điểm
  IconData get resultIcon {
    if (scorePercent >= 90) return Icons.emoji_events;
    if (scorePercent >= 70) return Icons.thumb_up;
    if (scorePercent >= 50) return Icons.sentiment_satisfied;
    return Icons.sentiment_dissatisfied;
  }

  /// Lấy màu dựa trên điểm
  Color get resultColor {
    if (scorePercent >= 90) return AppColors.warning; // Vàng gold
    if (scorePercent >= 70) return AppColors.success;
    if (scorePercent >= 50) return AppColors.info;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon kết quả
            Container(
              width: AppDimensions.dialogResultIconSize,
              height: AppDimensions.dialogResultIconSize,
              decoration: BoxDecoration(
                color: resultColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                resultIcon,
                color: resultColor,
                size: AppDimensions.iconXLarge,
              ),
            ),

            const SizedBox(height: AppDimensions.spaceLarge),

            // Thông báo kết quả
            Text(
              resultMessage,
              style: AppTextStyles.heading2.copyWith(
                color: resultColor,
              ),
            ),

            const SizedBox(height: AppDimensions.spaceDefault),

            // Điểm số chi tiết
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
                vertical: AppDimensions.paddingMedium,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Số câu đúng
                  _buildScoreItem(
                    icon: Icons.check_circle,
                    color: AppColors.success,
                    label: 'Đúng',
                    value: '$correctCount',
                  ),

                  Container(
                    width: AppDimensions.borderThin,
                    height: AppDimensions.dialogDividerHeight,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingLarge,
                    ),
                    color: AppColors.borderLight,
                  ),

                  // Số câu sai
                  _buildScoreItem(
                    icon: Icons.cancel,
                    color: AppColors.error,
                    label: 'Sai',
                    value: '${totalCount - correctCount}',
                  ),

                  Container(
                    width: AppDimensions.borderThin,
                    height: AppDimensions.dialogDividerHeight,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingLarge,
                    ),
                    color: AppColors.borderLight,
                  ),

                  // Phần trăm
                  _buildScoreItem(
                    icon: Icons.percent,
                    color: resultColor,
                    label: 'Điểm',
                    value: '$scorePercent%',
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.spaceXLarge),

            // Buttons
            Row(
              children: [
                // Nút thoát
                Expanded(
                  child: OutlinedButton(
                    onPressed: onExit,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingMedium,
                      ),
                      side: const BorderSide(color: AppColors.borderLight),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                    ),
                    child: Text(
                      'Thoát',
                      style: AppTextStyles.body1.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: AppDimensions.paddingMedium),

                // Nút học lại
                Expanded(
                  child: ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingMedium,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                    ),
                    child: Text(
                      'Học lại',
                      style: AppTextStyles.body1.copyWith(
                        color: AppColors.textWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Widget hiển thị mục điểm
  Widget _buildScoreItem({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: AppDimensions.iconSmall),
        const SizedBox(height: AppDimensions.paddingXSmall),
        Text(
          value,
          style: AppTextStyles.heading3.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
