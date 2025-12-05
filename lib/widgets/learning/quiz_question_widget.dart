import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget hiển thị câu hỏi trong chế độ quiz
class QuizQuestionWidget extends StatelessWidget {
  final String questionText;
  final String questionLabel;

  const QuizQuestionWidget({
    super.key,
    required this.questionText,
    required this.questionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.8),
            AppColors.primary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Nội dung câu hỏi
          Center(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Label (Từ vựng / Nghĩa)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingMedium,
                      vertical: AppDimensions.paddingSmall,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                    ),
                    child: Text(
                      questionLabel,
                      style: AppTextStyles.body3.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: AppDimensions.spaceDefault),
                  
                  // Text câu hỏi
                  Text(
                    questionText,
                    style: AppTextStyles.heading1.copyWith(
                      color: Colors.white,
                      fontSize: 32,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          
          // Icon trang trí
          Positioned(
            top: AppDimensions.paddingMedium,
            right: AppDimensions.paddingMedium,
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: const Icon(
                Icons.quiz,
                color: Colors.white,
                size: AppDimensions.iconMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
