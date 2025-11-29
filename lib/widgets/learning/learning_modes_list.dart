import 'package:flutter/material.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/models/enums/learning_mode.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget danh sách chế độ học
class LearningModesList extends StatelessWidget {
  final LessonModel lesson;
  final List<CardModel> cards;

  const LearningModesList({
    super.key,
    required this.lesson,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chọn chế độ học',
            style: AppTextStyles.heading2,
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          Column(
            children: [
              ...LearningMode.values.map((mode) {
                return Padding(
                  padding: const EdgeInsets.only(
                    bottom: AppDimensions.paddingSmall,
                  ),
                  child: _LearningModeCard(
                    mode: mode,
                    lesson: lesson,
                    cards: cards,
                  ),
                );
              }),
              const SizedBox(height: AppDimensions.spaceXLarge),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget thẻ chế độ học
class _LearningModeCard extends StatelessWidget {
  final LearningMode mode;
  final LessonModel lesson;
  final List<CardModel> cards;

  const _LearningModeCard({
    required this.mode,
    required this.lesson,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = Color(mode.colorValue);
    final icon = IconData(mode.iconCodePoint, fontFamily: 'MaterialIcons');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigateToLearningMode(context),
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            child: Row(
              children: [
                _ModeIconContainer(
                  iconColor: iconColor,
                  icon: icon,
                ),
                const SizedBox(width: AppDimensions.spaceDefault),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.displayName,
                        style: AppTextStyles.body1.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingXSmall),
                      Text(mode.description, style: AppTextStyles.body3),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.textSecondary,
                  size: AppDimensions.iconSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToLearningMode(BuildContext context) {
    switch (mode) {
      case LearningMode.flashcard:
        NavigationService.toFlashcardLearning(
          lesson: lesson,
          cards: cards,
        );
        break;
      case LearningMode.learn:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chế độ học đang phát triển')),
        );
        break;
      case LearningMode.test:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chế độ kiểm tra đang phát triển')),
        );
        break;
      case LearningMode.match:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chế độ ghép thẻ đang phát triển')),
        );
        break;
      case LearningMode.blast:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chế độ Blast đang phát triển')),
        );
        break;
    }
  }
}

/// Widget container icon chế độ học
class _ModeIconContainer extends StatelessWidget {
  final Color iconColor;
  final IconData icon;

  const _ModeIconContainer({
    required this.iconColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.iconHuge,
      height: AppDimensions.iconHuge,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [iconColor.withValues(alpha: 0.8), iconColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.3),
            blurRadius: AppDimensions.paddingSmall,
            spreadRadius: 0,
            offset: const Offset(0, AppDimensions.paddingXSmall),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: AppColors.textPrimary,
        size: AppDimensions.iconLarge,
      ),
    );
  }
}
