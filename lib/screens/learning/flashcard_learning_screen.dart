import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/models/enums/learning_mode.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/mission_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/learning/flashcard_progress_bar.dart';
import 'package:microquest/widgets/learning/flashcard_hint_widget.dart';
import 'package:microquest/widgets/learning/flashcard_card_widget.dart';
import 'package:microquest/widgets/learning/flashcard_action_buttons.dart';
import 'package:microquest/widgets/learning/flashcard_swipe_indicators.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/services/tts_service.dart';
import 'package:microquest/services/flashcard_queue_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// Màn hình học flashcard với spaced repetition
/// - Vuốt phải / Đã nhớ: ghi nhận đã thuộc, tăng progress
/// - Vuốt trái / Chưa nhớ: lặp lại thẻ cho đến khi nhớ
/// - Hỗ trợ Text-to-Speech và hiển thị hình ảnh
class FlashcardLearningScreen extends StatefulWidget {
  final LessonModel lesson;
  final List<CardModel> cards;
  final String? classId;

  const FlashcardLearningScreen({
    super.key,
    required this.lesson,
    required this.cards,
    this.classId,
  });

  @override
  State<FlashcardLearningScreen> createState() =>
      _FlashcardLearningScreenState();
}

class _FlashcardLearningScreenState extends State<FlashcardLearningScreen>
    with TickerProviderStateMixin {
  // Services
  late final TtsService _ttsService;
  late final FlashcardQueueService _queueService;

  // Animation controllers
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  late AnimationController _swipeController;
  late Animation<Offset> _swipeAnimation;

  // State variables
  bool _showBack = false;
  double _dragOffset = 0;
  bool? _swipeDirection; // true = right, false = left, null = none
  bool _isSpeaking = false;

  // Stream subscriptions
  StreamSubscription<bool>? _ttsSpeakingSubscription;
  StreamSubscription<bool>? _ttsAvailableSubscription;

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _initializeAnimations();
  }

  void _initializeServices() {
    _ttsService = TtsService();
    _queueService = FlashcardQueueService();
    _queueService.initialize(widget.cards);

    // Initialize TTS
    _ttsService.initialize();

    // Listen to TTS state changes
    _ttsSpeakingSubscription = _ttsService.isSpeakingStream.listen((
      isSpeaking,
    ) {
      if (mounted) {
        setState(() {
          _isSpeaking = isSpeaking;
        });
      }
    });

    _ttsAvailableSubscription = _ttsService.isAvailableStream.listen((
      isAvailable,
    ) {
      // TTS availability is handled via exception when speaking
    });

    // Lưu tiến độ học tập hiện tại sau khi build xong
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveCurrentLearningProgress();
    });
  }

  /// Lưu tiến độ học tập hiện tại vào Firestore
  Future<void> _saveCurrentLearningProgress() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final uid = authProvider.user?.uid;
    
    if (uid == null || uid.isEmpty) return;

    await userProvider.saveCurrentLearningProgress(
      uid: uid,
      lessonId: widget.lesson.id,
      lessonTitle: widget.lesson.title,
      mode: LearningMode.flashcard,
      currentIndex: _queueService.masteredCount,
      totalCards: _queueService.totalUniqueCards,
      classId: widget.classId,
    );
  }

  /// Cập nhật tiến độ học tập
  Future<void> _updateLearningProgress() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final uid = authProvider.user?.uid;
    
    if (uid == null || uid.isEmpty) return;

    await userProvider.updateCurrentLearningProgressIndex(
      uid,
      _queueService.masteredCount,
    );
  }

  /// Lưu tiến độ hoàn thành (giữ lại để hiển thị trên HomeScreen)
  Future<void> _saveCompletedProgress() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final uid = authProvider.user?.uid;
    
    if (uid == null || uid.isEmpty) return;

    // Lưu với currentIndex = totalCards để đánh dấu hoàn thành
    await userProvider.saveCurrentLearningProgress(
      uid: uid,
      lessonId: widget.lesson.id,
      lessonTitle: widget.lesson.title,
      mode: LearningMode.flashcard,
      currentIndex: _queueService.totalUniqueCards,
      totalCards: _queueService.totalUniqueCards,
      classId: widget.classId,
    );

    // Lưu lesson completion với score = 100 (flashcard hoàn thành = 100%)
    await userProvider.saveLessonCompletion(
      uid: uid,
      lessonId: widget.lesson.id,
      lessonTitle: widget.lesson.title,
      mode: LearningMode.flashcard,
      score: 100,
      classId: widget.classId,
    );
  }

  void _initializeAnimations() {
    // Flip animation controller
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );

    // Swipe animation controller
    _swipeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _swipeAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _flipController.dispose();
    _swipeController.dispose();
    _ttsService.dispose();
    _ttsSpeakingSubscription?.cancel();
    _ttsAvailableSubscription?.cancel();
    super.dispose();
  }

  /// Lật thẻ (xem mặt trước/sau)
  void _flipCard() {
    if (_showBack) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() {
      _showBack = !_showBack;
    });
  }

  /// Đánh dấu thẻ đã nhớ - tăng progress
  void _markAsRemembered() {
    if (_queueService.currentCard == null) return;

    _ttsService.stop();
    _queueService.markAsRemembered();
    _resetCardState();
    _updateLearningProgress(); // Cập nhật tiến độ
    _checkCompletion();
  }

  /// Đánh dấu thẻ chưa nhớ - đưa về cuối queue
  void _markAsNotRemembered() {
    if (_queueService.currentCard == null) return;

    _ttsService.stop();
    _queueService.markAsNotRemembered();
    _resetCardState();
  }

  /// Reset trạng thái thẻ sau khi chuyển
  void _resetCardState() {
    if (_showBack) {
      _flipController.reset();
      _showBack = false;
    }
    setState(() {
      _dragOffset = 0;
      _swipeDirection = null;
    });
  }

  /// Kiểm tra hoàn thành bài học
  void _checkCompletion() {
    if (!_queueService.hasCards) {
      _showCompletionDialog();
    }
  }

  /// Hiển thị dialog hoàn thành
  void _showCompletionDialog() {
    // Track learning completion
    _trackLearningCompletion();
    
    // Lưu tiến độ hoàn thành để hiển thị trên HomeScreen
    _saveCompletedProgress();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        title: const Row(
          children: [
            Icon(Icons.celebration, color: AppColors.success, size: 32),
            SizedBox(width: AppDimensions.spaceSmall),
            Text('Hoàn thành!', style: AppTextStyles.heading2),
          ],
        ),
        content: Text(
          'Bạn đã học thuộc tất cả ${_queueService.totalUniqueCards} thẻ!',
          style: AppTextStyles.body1,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _restartLearning();
            },
            child: const Text(
              'Học lại',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              NavigationService.pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: const Text('Hoàn tất'),
          ),
        ],
      ),
    );
  }

  /// Track learning completion cho missions
  Future<void> _trackLearningCompletion() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final classProvider = Provider.of<ClassProvider>(context, listen: false);
      final missionProvider = Provider.of<MissionProvider>(
        context,
        listen: false,
      );

      final uid = authProvider.user?.uid;
      if (uid == null) return;

      final userClassIds = classProvider.classes.map((c) => c.id).toList();

      final result = await missionProvider.recordLearningCompletion(
        uid: uid,
        mode: LearningMode.flashcard,
        userClassIds: userClassIds,
        lessonId: widget.lesson.id,
      );

      // Hiển thị thông báo nếu có mission được hoàn thành
      if (result != null && result.hasCompletedMissions && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Hoàn thành ${result.completedMissions.length} nhiệm vụ! +${result.totalXpEarned} XP',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      // Ignore tracking errors
    }
  }

  /// Học lại từ đầu
  void _restartLearning() {
    setState(() {
      _queueService.reset(widget.cards);
      _resetCardState();
    });
  }

  /// Xử lý bắt đầu kéo
  void _onDragStart(DragStartDetails details) {
    _swipeController.reset();
  }

  /// Xử lý khi đang kéo
  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dx;

      // Xác định hướng vuốt dựa trên offset
      if (_dragOffset > 20) {
        _swipeDirection = true; // right
      } else if (_dragOffset < -20) {
        _swipeDirection = false; // left
      } else {
        _swipeDirection = null;
      }
    });
  }

  /// Xử lý kết thúc kéo
  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dx;
    final screenWidth = MediaQuery.of(context).size.width;
    final threshold = screenWidth * 0.25;

    if (_dragOffset.abs() > threshold || velocity.abs() > 500) {
      // Vuốt đủ xa hoặc đủ nhanh
      if (_dragOffset > 0 || velocity > 500) {
        _animateSwipeOut(true); // right
      } else {
        _animateSwipeOut(false); // left
      }
    } else {
      // Trở về vị trí ban đầu
      _animateSnapBack();
    }
  }

  /// Animation vuốt ra ngoài màn hình
  void _animateSwipeOut(bool isRight) {
    final screenWidth = MediaQuery.of(context).size.width;
    final endOffset = isRight
        ? Offset(screenWidth * 1.5, 0)
        : Offset(-screenWidth * 1.5, 0);

    _swipeAnimation = Tween<Offset>(
      begin: Offset(_dragOffset, 0),
      end: endOffset,
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));

    _swipeController.forward().then((_) {
      if (isRight) {
        _markAsRemembered();
      } else {
        _markAsNotRemembered();
      }
      _swipeController.reset();
    });
  }

  /// Animation quay về vị trí ban đầu
  void _animateSnapBack() {
    _swipeAnimation = Tween<Offset>(
      begin: Offset(_dragOffset, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _swipeController, curve: Curves.easeOut));

    _swipeController.forward().then((_) {
      setState(() {
        _dragOffset = 0;
        _swipeDirection = null;
      });
      _swipeController.reset();
    });
  }

  /// Phát âm thẻ hiện tại
  Future<void> _speakCurrentCard() async {
    final currentCard = _queueService.currentCard;
    if (currentCard == null) return;

    try {
      final textToSpeak = _showBack ? currentCard.back : currentCard.front;
      await _ttsService.speak(textToSpeak);
    } on TtsNotAvailableException {
      _showTtsUnavailableMessage();
    }
  }

  /// Mở Play Store để cài Google TTS
  Future<void> _openPlayStoreForTts() async {
    const packageName = 'com.google.android.tts';
    final playStoreUrl = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );
    final marketUrl = Uri.parse('market://details?id=$packageName');

    try {
      if (await canLaunchUrl(marketUrl)) {
        await launchUrl(marketUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(playStoreUrl)) {
        await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không thể mở Play Store. Vui lòng cài thủ công.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể mở Play Store'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Hiển thị thông báo TTS không khả dụng
  void _showTtsUnavailableMessage() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.volume_off, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text('TTS chưa khả dụng. Vui lòng cài Google TTS.'),
            ),
          ],
        ),
        backgroundColor: AppColors.warning,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: 'Cài đặt',
          textColor: Colors.white,
          onPressed: _openPlayStoreForTts,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const AppScaffold(
        title: 'Thẻ ghi nhớ',
        showBackButton: true,
        body: EmptyStateView(icon: Icons.style, message: 'Không có thẻ nào'),
      );
    }

    final currentCard = _queueService.currentCard;

    return AppScaffold(
      title: 'Thẻ ghi nhớ',
      showBackButton: true,
      onBack: () {
        _ttsService.stop();
        NavigationService.pop();
      },
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
          onPressed: _restartLearning,
          tooltip: 'Học lại',
        ),
      ],
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmallScreen = constraints.maxHeight < 600;
            final spacing = isSmallScreen
                ? AppDimensions.spaceSmall
                : AppDimensions.spaceLarge;

            return Column(
              children: [
                FlashcardProgressBar(
                  masteredCount: _queueService.masteredCount,
                  totalCount: _queueService.totalUniqueCards,
                  progressPercent: _queueService.progressPercent,
                ),
                SizedBox(height: isSmallScreen ? 8 : AppDimensions.spaceLarge),
                if (!isSmallScreen) FlashcardHintWidget(showBack: _showBack),
                SizedBox(height: isSmallScreen ? 8 : AppDimensions.spaceLarge),
                _buildFlashcardSection(currentCard),
                SizedBox(height: spacing),
                FlashcardActionButtons(
                  isSpeaking: _isSpeaking,
                  onNotRemembered: _markAsNotRemembered,
                  onSpeak: _speakCurrentCard,
                  onRemembered: _markAsRemembered,
                ),
                SizedBox(height: isSmallScreen ? 8 : AppDimensions.spaceLarge),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Widget vùng flashcard
  Widget _buildFlashcardSection(CardModel? currentCard) {
    if (currentCard == null) {
      return const Expanded(
        child: Center(
          child: Text('Hoàn thành!', style: AppTextStyles.heading2),
        ),
      );
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceLarge,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Swipe indicators
            FlashcardSwipeIndicators(swipeDirection: _swipeDirection),
            // Flashcard với gesture
            GestureDetector(
              onTap: _flipCard,
              onHorizontalDragStart: _onDragStart,
              onHorizontalDragUpdate: _onDragUpdate,
              onHorizontalDragEnd: _onDragEnd,
              child: AnimatedBuilder(
                animation: Listenable.merge([_swipeController, _flipAnimation]),
                builder: (context, child) {
                  // Tính toán offset
                  final offset = _swipeController.isAnimating
                      ? _swipeAnimation.value.dx
                      : _dragOffset;

                  return FlashcardCardWidget(
                    card: currentCard,
                    showBack: _showBack,
                    flipProgress: _flipAnimation.value,
                    dragOffset: offset,
                    swipeDirection: _swipeDirection,
                    isSpeaking: _isSpeaking,
                    onFlip: _flipCard,
                    onSpeak: () => _speakCurrentCard(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
