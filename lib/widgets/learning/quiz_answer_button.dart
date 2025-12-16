import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

/// Widget button đáp án trong chế độ quiz
class QuizAnswerButton extends StatelessWidget {
  final String answerText;
  final int index;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final VoidCallback onTap;

  const QuizAnswerButton({
    super.key,
    required this.answerText,
    required this.index,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.onTap,
  });

  /// Lấy màu viền dựa trên trạng thái
  Color _getBorderColor() {
    if (!showResult) {
      return isSelected ? AppColors.primary : AppColors.borderLight;
    }
    
    // Hiển thị kết quả
    if (isCorrect) {
      return AppColors.success;
    }
    if (isSelected && !isCorrect) {
      return AppColors.error;
    }
    return AppColors.borderLight;
  }

  /// Lấy màu nền dựa trên trạng thái
  Color _getBackgroundColor() {
    if (!showResult) {
      return isSelected 
          ? AppColors.primary.withValues(alpha: 0.1) 
          : AppColors.cardBackground;
    }
    
    // Hiển thị kết quả
    if (isCorrect) {
      return AppColors.success.withValues(alpha: 0.15);
    }
    if (isSelected && !isCorrect) {
      return AppColors.error.withValues(alpha: 0.15);
    }
    return AppColors.cardBackground;
  }

  /// Lấy icon kết quả
  Widget? _getResultIcon() {
    if (!showResult) return null;
    
    if (isCorrect) {
      return const Icon(
        Icons.check_circle,
        color: AppColors.success,
        size: AppDimensions.iconMedium,
      );
    }
    if (isSelected && !isCorrect) {
      return const Icon(
        Icons.cancel,
        color: AppColors.error,
        size: AppDimensions.iconMedium,
      );
    }
    return null;
  }

  /// Lấy label đáp án (A, B, C, D)
  String _getAnswerLabel() {
    const labels = ['A', 'B', 'C', 'D'];
    return labels[index];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: _getBorderColor(),
          width: 2,
        ),
        boxShadow: isSelected || (showResult && isCorrect)
            ? [
                BoxShadow(
                  color: _getBorderColor().withValues(alpha: 0.3),
                  blurRadius: 8,
                  spreadRadius: 0,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: showResult ? null : onTap,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            child: Stack(
              children: [
                // Label đáp án (A, B, C, D)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    width: AppDimensions.answerIndicatorSize,
                    height: AppDimensions.answerIndicatorSize,
                    decoration: BoxDecoration(
                      color: _getBorderColor().withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _getAnswerLabel(),
                      style: AppTextStyles.body2.copyWith(
                        color: _getBorderColor(),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                
                // Nội dung đáp án
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingSmall,
                    ),
                    child: Text(
                      answerText,
                      style: AppTextStyles.body1.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                
                // Icon kết quả
                if (_getResultIcon() != null)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: _getResultIcon()!,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
