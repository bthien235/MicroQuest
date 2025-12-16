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
        Row(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.warning, Color(0xFFFFD93D)],
              ).createShader(bounds),
              child: const Icon(
                Icons.military_tech,
                color: AppColors.textPrimary,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Tiến trình Level',
              style: AppTextStyles.heading3,
            ),
          ],
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close, color: Colors.grey.shade400),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildLevelBadge(int level) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [AppColors.warning, Color(0xFFFFD93D)],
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
          const Text(
            'CẤP',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$level',
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 28,
              fontWeight: FontWeight.bold,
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
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const SizedBox(width: 4),
            Text(
              '$currentXp XP',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (hasNextLevel) ...[
          const SizedBox(height: 4),
          Text(
            'Còn $xpToNext XP để lên cấp',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14,
            ),
          ),
        ] else ...[
          const SizedBox(height: 4),
          Text(
            'Đã đạt cấp tối đa!',
            style: TextStyle(
              color: AppColors.success,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProgressBar(double progress) {
    return Container(
      height: 16,
      decoration: BoxDecoration(
        // Phần chưa đạt - màu xám nhạt
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.warning,
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.warning, Color(0xFFFFD93D)],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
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
        style: TextStyle(
          color: Colors.grey.shade400,
          fontSize: 12,
        ),
      );
    }

    return Text(
      '$currentXp / $nextLevelXp XP',
      style: TextStyle(
        color: Colors.grey.shade400,
        fontSize: 12,
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.warning,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Đóng',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
