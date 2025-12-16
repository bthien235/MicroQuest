import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/models/enums/learning_mode.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/providers/test_room_provider.dart';
import 'package:microquest/providers/match_room_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/screens/learning/test_room_screen.dart';
import 'package:microquest/screens/learning/test_question_screen.dart';
import 'package:microquest/screens/learning/match_room_screen.dart';
import 'package:microquest/screens/learning/match_game_screen.dart';
import 'package:microquest/screens/learning/laser_game_screen.dart';
import 'package:microquest/widgets/learning/test_config_dialog.dart';
import 'package:microquest/widgets/learning/match_config_dialog.dart';
import 'package:microquest/widgets/dialogs/room_code_input_dialog.dart';

/// Widget danh sách chế độ học
class LearningModesList extends StatelessWidget {
  final LessonModel lesson;
  final List<CardModel> cards;
  final String? classId;

  const LearningModesList({
    super.key,
    required this.lesson,
    required this.cards,
    this.classId,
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
                    classId: classId,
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
  final String? classId;

  const _LearningModeCard({
    required this.mode,
    required this.lesson,
    required this.cards,
    this.classId,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = Color(mode.colorValue);
    final icon = IconData(mode.iconCodePoint, fontFamily: 'MaterialIcons');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight, width: AppDimensions.borderThin),
      ),
      child: Material(
        color: AppColors.transparent,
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
          classId: classId,
        );
        break;
      case LearningMode.learn:
        NavigationService.toQuizLearning(
          lesson: lesson,
          cards: cards,
          classId: classId,
        );
        break;
      case LearningMode.test:
        _showTestOptions(context);
        break;
      case LearningMode.match:
        _showMatchOptions(context);
        break;
      case LearningMode.game:
        _navigateToLaserGame(context);
        break;
    }
  }

  void _showTestOptions(BuildContext context) {
    // Check minimum cards
    if (cards.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cần ít nhất 4 thẻ để kiểm tra')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      builder: (ctx) => _TestOptionsSheet(
        lesson: lesson,
        cards: cards,
      ),
    );
  }

  void _showMatchOptions(BuildContext context) {
    // Check minimum cards
    if (cards.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cần ít nhất 4 thẻ để chơi ghép thẻ')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      builder: (ctx) => _MatchOptionsSheet(
        lesson: lesson,
        cards: cards,
      ),
    );
  }

  void _navigateToLaserGame(BuildContext context) {
    // Check minimum cards
    if (cards.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cần ít nhất 2 thẻ để chơi trò chơi')),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LaserGameScreen(
          lesson: lesson,
          cards: cards,
        ),
      ),
    );
  }
}

/// Bottom sheet chọn loại kiểm tra
class _TestOptionsSheet extends StatelessWidget {
  final LessonModel lesson;
  final List<CardModel> cards;

  const _TestOptionsSheet({
    required this.lesson,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Chế độ kiểm tra', style: AppTextStyles.heading2),
          const SizedBox(height: AppDimensions.spaceLarge),
          _buildOption(
            context,
            icon: Icons.person,
            title: 'Kiểm tra một mình',
            subtitle: 'Tự kiểm tra kiến thức của bạn',
            onTap: () => _startSoloTest(context),
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          _buildOption(
            context,
            icon: Icons.group_add,
            title: 'Tạo phòng kiểm tra',
            subtitle: 'Mời bạn bè cùng thi đấu',
            onTap: () => _createRoom(context),
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          _buildOption(
            context,
            icon: Icons.meeting_room,
            title: 'Tham gia phòng',
            subtitle: 'Nhập mã để vào phòng kiểm tra',
            onTap: () => _joinRoom(context),
          ),
          const SizedBox(height: AppDimensions.spaceLarge),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Row(
          children: [
            Container(
              width: AppDimensions.cardIconContainerSize,
              height: AppDimensions.cardIconContainerSize,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: AppDimensions.spaceDefault),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.body1),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: AppDimensions.iconSmall,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  void _startSoloTest(BuildContext context) {
    // Lưu navigator trước khi đóng bottom sheet
    final navigator = Navigator.of(context);
    navigator.pop();
    
    showDialog(
      context: context,
      builder: (dialogContext) => TestConfigDialog(
        maxQuestions: cards.length,
        onStart: (questionCount, timePerQuestion, isMultiplayer) {
          navigator.push(
            MaterialPageRoute(
              builder: (_) => TestQuestionScreen(
                cards: cards,
                questionCount: questionCount,
                timePerQuestion: timePerQuestion,
                isMultiplayer: false,
              ),
            ),
          );
        },
      ),
    );
  }

  void _createRoom(BuildContext context) {
    // Lưu references trước khi đóng bottom sheet
    final navigator = Navigator.of(context);
    final authProvider = context.read<AuthProvider>();
    final testRoomProvider = context.read<TestRoomProvider>();
    navigator.pop();
    
    showDialog(
      context: context,
      builder: (dialogContext) => TestConfigDialog(
        maxQuestions: cards.length,
        onStart: (questionCount, timePerQuestion, _) {
          final user = authProvider.user;
          if (user == null) return;

          testRoomProvider.createRoom(
            lesson: lesson,
            host: user,
            questionCount: questionCount,
            timePerQuestion: timePerQuestion,
            totalCards: cards.length,
          );

          navigator.push(
            MaterialPageRoute(
              builder: (_) => TestRoomScreen(
                cards: cards,
                isHost: true,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _joinRoom(BuildContext context) async {
    final navigator = Navigator.of(context);
    final authProvider = context.read<AuthProvider>();
    final testRoomProvider = context.read<TestRoomProvider>();
    navigator.pop();

    final roomCode = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const RoomCodeInputDialog(
        title: 'Nhập mã phòng kiểm tra',
        accentColor: AppColors.primary,
      ),
    );

    if (roomCode == null) return;

    final user = authProvider.user;
    if (user == null) return;

    await testRoomProvider.joinRoom(
      roomCode: roomCode,
      user: user,
    );

    navigator.push(
      MaterialPageRoute(
        builder: (_) => TestRoomScreen(
          cards: cards,
          isHost: false,
        ),
      ),
    );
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

/// Bottom sheet chọn loại ghép thẻ
class _MatchOptionsSheet extends StatelessWidget {
  final LessonModel lesson;
  final List<CardModel> cards;

  const _MatchOptionsSheet({
    required this.lesson,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Chế độ ghép thẻ', style: AppTextStyles.heading2),
          const SizedBox(height: AppDimensions.spaceLarge),
          _buildOption(
            context,
            icon: Icons.person,
            title: 'Chơi một mình',
            subtitle: 'Tự luyện tập ghép thẻ',
            onTap: () => _startSoloMatch(context),
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          _buildOption(
            context,
            icon: Icons.group_add,
            title: 'Tạo phòng chơi',
            subtitle: 'Mời bạn bè cùng thi đấu',
            onTap: () => _createMatchRoom(context),
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          _buildOption(
            context,
            icon: Icons.meeting_room,
            title: 'Tham gia phòng',
            subtitle: 'Nhập mã để vào phòng chơi',
            onTap: () => _joinMatchRoom(context),
          ),
          const SizedBox(height: AppDimensions.spaceLarge),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Row(
          children: [
            Container(
              width: AppDimensions.cardIconContainerSize,
              height: AppDimensions.cardIconContainerSize,
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Icon(icon, color: AppColors.info),
            ),
            const SizedBox(width: AppDimensions.spaceDefault),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.body1),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: AppDimensions.iconSmall,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  void _startSoloMatch(BuildContext context) {
    final navigator = Navigator.of(context);
    navigator.pop();
    
    showDialog(
      context: context,
      builder: (dialogContext) => MatchConfigDialog(
        maxCards: cards.length,
        onStart: (cardCount, gameDuration, isMultiplayer) {
          navigator.push(
            MaterialPageRoute(
              builder: (_) => MatchGameScreen(
                cards: cards,
                cardCount: cardCount,
                gameDuration: gameDuration,
                isMultiplayer: false,
              ),
            ),
          );
        },
      ),
    );
  }

  void _createMatchRoom(BuildContext context) {
    final navigator = Navigator.of(context);
    final authProvider = context.read<AuthProvider>();
    final matchRoomProvider = context.read<MatchRoomProvider>();
    navigator.pop();
    
    showDialog(
      context: context,
      builder: (dialogContext) => MatchConfigDialog(
        maxCards: cards.length,
        onStart: (cardCount, gameDuration, _) {
          final user = authProvider.user;
          if (user == null) return;

          matchRoomProvider.createRoom(
            lesson: lesson,
            host: user,
            cardCount: cardCount,
            gameDuration: gameDuration,
            totalCards: cards.length,
          );

          navigator.push(
            MaterialPageRoute(
              builder: (_) => MatchRoomScreen(
                cards: cards,
                isHost: true,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _joinMatchRoom(BuildContext context) async {
    final navigator = Navigator.of(context);
    final authProvider = context.read<AuthProvider>();
    final matchRoomProvider = context.read<MatchRoomProvider>();
    navigator.pop();

    final roomCode = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const RoomCodeInputDialog(
        title: 'Nhập mã phòng ghép thẻ',
        accentColor: AppColors.info,
      ),
    );

    if (roomCode == null) return;

    final user = authProvider.user;
    if (user == null) return;

    await matchRoomProvider.joinRoom(
      roomCode: roomCode,
      user: user,
    );

    navigator.push(
      MaterialPageRoute(
        builder: (_) => MatchRoomScreen(
          cards: cards,
          isHost: false,
        ),
      ),
    );
  }
}
