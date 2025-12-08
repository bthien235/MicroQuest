import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Widget hiển thị header HUD của game Laser
class LaserGameHeader extends StatelessWidget {
  final int lives;
  final int score;
  final bool isPaused;
  final bool isGameOver;
  final bool hasPlanes;
  final VoidCallback onBack;
  final VoidCallback onTogglePause;

  const LaserGameHeader({
    super.key,
    required this.lives,
    required this.score,
    required this.isPaused,
    required this.isGameOver,
    required this.hasPlanes,
    required this.onBack,
    required this.onTogglePause,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLeftSection(),
              _buildScoreSection(),
              _buildPauseButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeftSection() {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 16),
        _buildLivesIndicator(),
      ],
    );
  }

  Widget _buildLivesIndicator() {
    return Row(
      children: List.generate(
        3,
        (i) => Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Icon(
            i < lives ? Icons.shield : Icons.shield_outlined,
            color: i < lives ? Colors.cyanAccent : Colors.grey,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildScoreSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        border: Border.all(color: AppColors.warning.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withOpacity(0.2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: AppColors.warning, size: 20),
          const SizedBox(width: 4),
          Text(
            '$score',
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.warning,
              fontFamily: 'monospace',
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPauseButton() {
    if (isGameOver || !hasPlanes) {
      return const SizedBox(width: 40);
    }

    return GestureDetector(
      onTap: onTogglePause,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          isPaused ? Icons.play_arrow : Icons.pause,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
