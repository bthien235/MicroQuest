import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/providers/level_provider.dart';
import 'package:microquest/providers/user_provider.dart';

/// Dialog hiển thị tiến trình level và XP
class LevelProgressDialog extends StatelessWidget {
  const LevelProgressDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const LevelProgressDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final levelProvider = context.watch<LevelProvider>();
    final user = userProvider.user;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final currentLevel = user.level;
    final currentXp = user.xp;
    final nextLevel = levelProvider.getNextLevel(currentLevel);
    // Tính progress dựa trên currentXp / nextLevelXp
    final nextLevelXp = nextLevel?.xpRequired ?? currentXp;
    final progress = nextLevel != null
        ? (currentXp / nextLevelXp).clamp(0.0, 1.0)
        : 1.0;
    final xpToNext = nextLevel != null ? nextLevelXp - currentXp : 0;

    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.85).clamp(280.0, 360.0);
    final dialogMaxHeight = screenSize.height * 0.8;

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: dialogMaxHeight),
        padding: const EdgeInsets.all(AppDimensions.cardPadding),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildLevelBadge(currentLevel),
              const SizedBox(height: 20),
              _buildXpInfo(currentXp, xpToNext, nextLevel != null),
              const SizedBox(height: 16),
              _buildProgressBar(progress),
              const SizedBox(height: 12),
              _buildProgressText(
                currentXp,
                nextLevelXp,
                nextLevel != null,
              ),
              const SizedBox(height: 24),
              _buildCloseButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [AppColors.warning, AppColors.streakYellow],
                ).createShader(bounds),
                child: const Icon(
                  Icons.military_tech,
                  color: AppColors.textPrimary,
                  size: AppDimensions.iconDefault,
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSmall),
              const Flexible(
                child: Text(
                  'Tiến trình Level',
                  style: AppTextStyles.heading3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close, color: AppColors.grey400),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildLevelBadge(int level) {
    return Container(
      width: AppDimensions.dialogResultIconSize,
      height: AppDimensions.dialogResultIconSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [AppColors.warning, AppColors.streakYellow],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withValues(alpha: 0.4),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'CẤP',
            style: AppTextStyles.textXSmall.copyWith(
              color: AppColors.primaryBackground,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$level',
            style: AppTextStyles.displaySmall.copyWith(
              color: AppColors.primaryBackground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXpInfo(int currentXp, int xpToNext, bool hasNextLevel) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.star,
              color: AppColors.amber,
              size: AppDimensions.iconMedium,
            ),
            const SizedBox(width: AppDimensions.spaceXSmall),
            Flexible(
              child: Text(
                '$currentXp XP',
                style: AppTextStyles.dialogTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        if (hasNextLevel) ...[
          const SizedBox(height: AppDimensions.spaceXSmall),
          Text(
            'Còn $xpToNext XP để lên cấp',
            style: AppTextStyles.body2.copyWith(color: AppColors.grey400),
          ),
        ] else ...[
          const SizedBox(height: AppDimensions.spaceXSmall),
          Text(
            'Đã đạt cấp tối đa!',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProgressBar(double progress) {
    return Container(
      height: AppDimensions.spaceDefault,
      decoration: BoxDecoration(
        // Phần chưa đạt - màu xám nhạt
        color: AppColors.progressBackgroundLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall + 2),
        border: Border.all(
          color: AppColors.warning,
          width: AppDimensions.borderThick,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.warning, AppColors.streakYellow],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppDimensions.radiusSmall),
                  bottomLeft: Radius.circular(AppDimensions.radiusSmall),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressText(
    int currentXp,
    int nextLevelXp,
    bool hasNextLevel,
  ) {
    if (!hasNextLevel) {
      return Text(
        'MAX',
        style: AppTextStyles.body3.copyWith(color: AppColors.grey400),
      );
    }

    return Text(
      '$currentXp / $nextLevelXp XP',
      style: AppTextStyles.body3.copyWith(color: AppColors.grey400),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.warning,
          foregroundColor: AppColors.primaryBackground,
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.paddingMedium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          ),
        ),
        child: Text(
          'Đóng',
          style: AppTextStyles.button.copyWith(
            color: AppColors.primaryBackground,
          ),
        ),
      ),
    );
  }
}
