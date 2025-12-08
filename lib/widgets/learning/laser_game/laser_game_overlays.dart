import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Widget hiển thị overlay bắt đầu game
class LaserGameStartOverlay extends StatelessWidget {
  final VoidCallback onStart;

  const LaserGameStartOverlay({
    super.key,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassOverlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.rocket, color: AppColors.warning, size: 60),
          const SizedBox(height: 20),
          const Text(
            'NHIỆM VỤ',
            style: TextStyle(
              color: AppColors.warning,
              fontSize: 14,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'BẢO VỆ LASER',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 20),
          _buildInstructionRow('ĐẠN', 'MẶT TRƯỚC THẺ'),
          const SizedBox(height: 8),
          _buildInstructionRow('MỤC TIÊU', 'MẶT SAU THẺ'),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: onStart,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
            ),
            child: const Text(
              'BẮT ĐẦU',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      width: 250,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget hiển thị countdown trước khi bắt đầu game
class LaserGameCountdownOverlay extends StatelessWidget {
  final int countdown;
  final bool showStartText;
  final Animation<double> scaleAnimation;
  final AnimationController animationController;

  const LaserGameCountdownOverlay({
    super.key,
    required this.countdown,
    this.showStartText = false,
    required this.scaleAnimation,
    required this.animationController,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = showStartText ? 'BẮT ĐẦU' : '$countdown';
    final textColor = showStartText ? AppColors.warning : AppColors.primary;

    return Container(
      color: Colors.black54,
      child: Center(
        child: AnimatedBuilder(
          animation: animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: scaleAnimation.value,
              child: Opacity(
                opacity: 1 - animationController.value,
                child: Text(
                  displayText,
                  style: TextStyle(
                    color: textColor,
                    fontSize: showStartText ? 60 : 100,
                    fontWeight: FontWeight.w900,
                    letterSpacing: showStartText ? 4 : 0,
                    shadows: [
                      BoxShadow(
                        color: textColor.withOpacity(0.8),
                        blurRadius: 50,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Widget hiển thị overlay tạm dừng
class LaserGamePauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;

  const LaserGamePauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassOverlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'TẠM DỪNG',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 30),
          OutlinedButton(
            onPressed: onResume,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.cyanAccent),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            ),
            child: const Text(
              'TIẾP TỤC',
              style: TextStyle(color: Colors.cyanAccent),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRestart,
            child: const Text(
              'CHƠI LẠI TỪ ĐẦU',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget hiển thị overlay game over
class LaserGameOverOverlay extends StatelessWidget {
  final int score;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const LaserGameOverOverlay({
    super.key,
    required this.score,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassOverlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'NHIỆM VỤ THẤT BẠI',
            style: TextStyle(
              color: AppColors.error,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'ĐIỂM: $score',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: onExit,
                child: const Text(
                  'THOÁT',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(width: 20),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 16,
                  ),
                ),
                child: const Text(
                  'THỬ LẠI',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget base cho glass overlay
class _GlassOverlay extends StatelessWidget {
  final Widget child;

  const _GlassOverlay({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            margin: const EdgeInsets.symmetric(horizontal: 32),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
