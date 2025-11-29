import 'package:flutter/material.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/routes/navigation_service.dart';

class FlashcardLearningScreen extends StatefulWidget {
  final LessonModel lesson;
  final List<CardModel> cards;

  const FlashcardLearningScreen({
    super.key,
    required this.lesson,
    required this.cards,
  });

  @override
  State<FlashcardLearningScreen> createState() =>
      _FlashcardLearningScreenState();
}

class _FlashcardLearningScreenState extends State<FlashcardLearningScreen>
    with SingleTickerProviderStateMixin {
  int currentCardIndex = 0;
  bool showBack = false;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (showBack) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() {
      showBack = !showBack;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const AppScaffold(
        title: 'Thẻ ghi nhớ',
        showBackButton: true,
        body: EmptyStateView(
          icon: Icons.style,
          message: 'Không có thẻ nào',
        ),
      );
    }

    return AppScaffold(
      title: 'Thẻ ghi nhớ',
      showBackButton: true,
      onBack: () => NavigationService.pop(),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.white),
          onPressed: () {
            // Settings
          },
        ),
      ],
      body: Column(
        children: [
          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tiến độ',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${((currentCardIndex + 1) / widget.cards.length * 100).toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (currentCardIndex + 1) / widget.cards.length,
                    backgroundColor: const Color(0xFF2D3748),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.green,
                    ),
                    minHeight: 10,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Hint text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app, color: Colors.blue.shade300, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    showBack ? 'Nhấn để xem từ' : 'Nhấn để xem nghĩa',
                    style: TextStyle(
                      color: Colors.blue.shade300,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Flashcard with 3D flip animation
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                onTap: _flipCard,
                child: AnimatedBuilder(
                  animation: _flipAnimation,
                  builder: (context, child) {
                    final angle = _flipAnimation.value * 3.14159; // π radians
                    final isFront = angle < 1.5708; // π/2 radians (90 degrees)

                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001) // perspective
                        ..rotateY(angle),
                      child: isFront
                          ? _buildCardFace(
                              text: widget.cards[currentCardIndex].front,
                              label: 'Từ vựng',
                              colors: [
                                Colors.blue.shade700,
                                Colors.blue.shade500,
                              ],
                              shadowColor: Colors.blue,
                            )
                          : Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..rotateY(3.14159), // Flip back side
                              child: _buildCardFace(
                                text: widget.cards[currentCardIndex].back,
                                label: 'Nghĩa',
                                colors: [
                                  Colors.purple.shade700,
                                  Colors.purple.shade500,
                                ],
                                shadowColor: Colors.purple,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  icon: Icons.close,
                  label: 'Chưa nhớ',
                  color: Colors.red,
                  onTap: () {
                    _nextCard();
                  },
                ),
                _buildActionButton(
                  icon: Icons.volume_up,
                  label: 'Phát âm',
                  color: Colors.blue,
                  onTap: () {
                    // Play audio
                  },
                ),
                _buildActionButton(
                  icon: Icons.check,
                  label: 'Đã nhớ',
                  color: Colors.green,
                  onTap: () {
                    _nextCard();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardFace({
    required String text,
    required String label,
    required List<Color> colors,
    required Color shadowColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: const Icon(Icons.flip, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  void _nextCard() {
    setState(() {
      if (showBack) {
        _flipController.reverse();
        showBack = false;
      }

      if (currentCardIndex < widget.cards.length - 1) {
        currentCardIndex++;
      } else {
        // Show completion screen
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hoàn thành bài học!'),
            backgroundColor: AppColors.success,
          ),
        );
        NavigationService.pop();
      }
    });
  }
}
