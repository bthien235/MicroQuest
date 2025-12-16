import 'dart:math';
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
import 'package:microquest/widgets/learning/quiz_question_widget.dart';
import 'package:microquest/widgets/learning/quiz_answer_button.dart';
import 'package:microquest/widgets/learning/quiz_progress_bar.dart';
import 'package:microquest/widgets/learning/quiz_result_dialog.dart';
import 'package:microquest/routes/navigation_service.dart';

/// Màn hình học với câu hỏi trắc nghiệm
class QuizLearningScreen extends StatefulWidget {
  final LessonModel lesson;
  final List<CardModel> cards;
  final String? classId;

  const QuizLearningScreen({
    super.key,
    required this.lesson,
    required this.cards,
    this.classId,
  });

  @override
  State<QuizLearningScreen> createState() => _QuizLearningScreenState();
}

class _QuizLearningScreenState extends State<QuizLearningScreen> {
  final Random _random = Random();

  late List<CardModel> _shuffledCards;
  late List<String> _currentAnswers;
  late String _correctAnswer;
  late bool _showFrontAsQuestion;

  int _currentIndex = 0;
  int _correctCount = 0;
  int? _selectedAnswerIndex;
  bool _showResult = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _initializeQuiz();
    // Lưu tiến độ sau khi build xong để tránh lỗi setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveCurrentLearningProgress();
    });
  }

  /// Khởi tạo quiz
  void _initializeQuiz() {
    _shuffledCards = List.from(widget.cards)..shuffle(_random);
    _currentIndex = 0;
    _correctCount = 0;
    _selectedAnswerIndex = null;
    _showResult = false;
    _generateQuestion();
  }

  /// Lưu tiến độ học tập hiện tại
  Future<void> _saveCurrentLearningProgress() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final uid = authProvider.user?.uid;
    
    if (uid == null || uid.isEmpty) return;

    await userProvider.saveCurrentLearningProgress(
      uid: uid,
      lessonId: widget.lesson.id,
      lessonTitle: widget.lesson.title,
      mode: LearningMode.learn,
      currentIndex: _currentIndex,
      totalCards: _shuffledCards.length,
      classId: widget.classId,
    );
  }

  /// Cập nhật tiến độ học tập
  Future<void> _updateLearningProgress() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final uid = authProvider.user?.uid;
    
    if (uid == null || uid.isEmpty) return;

    await userProvider.updateCurrentLearningProgressIndex(uid, _currentIndex);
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
      mode: LearningMode.learn,
      currentIndex: _shuffledCards.length,
      totalCards: _shuffledCards.length,
      classId: widget.classId,
    );

    // Tính score thực tế (phần trăm đúng)
    final score = (_correctCount / _shuffledCards.length * 100).round();

    // Lưu lesson completion - chỉ tính hoàn thành khi score = 100%
    await userProvider.saveLessonCompletion(
      uid: uid,
      lessonId: widget.lesson.id,
      lessonTitle: widget.lesson.title,
      mode: LearningMode.learn,
      score: score,
      classId: widget.classId,
    );
  }

  /// Tạo câu hỏi mới
  void _generateQuestion() {
    if (_currentIndex >= _shuffledCards.length) return;

    final currentCard = _shuffledCards[_currentIndex];

    // Random hướng câu hỏi (front→back hoặc back→front)
    _showFrontAsQuestion = _random.nextBool();

    // Đáp án đúng
    _correctAnswer = _showFrontAsQuestion
        ? currentCard.back
        : currentCard.front;

    // Tạo danh sách đáp án (1 đúng + 3 sai)
    final wrongAnswers = _generateWrongAnswers(currentCard);
    _currentAnswers = [_correctAnswer, ...wrongAnswers]..shuffle(_random);

    _selectedAnswerIndex = null;
    _showResult = false;
  }

  /// Tạo 3 đáp án sai từ các card khác
  List<String> _generateWrongAnswers(CardModel currentCard) {
    final otherCards =
        widget.cards.where((card) => card.id != currentCard.id).toList()
          ..shuffle(_random);

    final wrongAnswers = <String>[];
    for (final card in otherCards) {
      if (wrongAnswers.length >= 3) break;
      final answer = _showFrontAsQuestion ? card.back : card.front;
      if (!wrongAnswers.contains(answer) && answer != _correctAnswer) {
        wrongAnswers.add(answer);
      }
    }

    // Nếu không đủ 3 đáp án sai, thêm placeholder
    while (wrongAnswers.length < 3) {
      wrongAnswers.add('---');
    }

    return wrongAnswers;
  }

  /// Xử lý khi chọn đáp án
  void _onAnswerSelected(int index) {
    if (_showResult) return;

    setState(() {
      _selectedAnswerIndex = index;
      _isCorrect = _currentAnswers[index] == _correctAnswer;
      _showResult = true;

      if (_isCorrect) {
        _correctCount++;
      }
    });

    // Tự động chuyển câu sau 1.5 giây
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _nextQuestion();
      }
    });
  }

  /// Chuyển sang câu tiếp theo
  void _nextQuestion() {
    if (_currentIndex < _shuffledCards.length - 1) {
      setState(() {
        _currentIndex++;
        _generateQuestion();
      });
      _updateLearningProgress();
    } else {
      // Hiển thị dialog kết quả
      _showCompletionDialog();
    }
  }

  /// Hiển thị dialog kết quả
  void _showCompletionDialog() {
    // Track learning completion
    _trackLearningCompletion();
    
    // Lưu tiến độ hoàn thành để hiển thị trên HomeScreen
    _saveCompletedProgress();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => QuizResultDialog(
        correctCount: _correctCount,
        totalCount: _shuffledCards.length,
        onRetry: () {
          Navigator.of(context).pop();
          setState(() {
            _initializeQuiz();
          });
        },
        onExit: () {
          Navigator.of(context).pop();
          NavigationService.pop();
        },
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
        mode: LearningMode.learn,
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

  @override
  Widget build(BuildContext context) {
    // Kiểm tra số lượng card tối thiểu
    if (widget.cards.length < 4) {
      return AppScaffold(
        title: 'Học',
        showBackButton: true,
        body: EmptyStateView(
          icon: Icons.school,
          message: 'Cần ít nhất 4 thẻ để sử dụng chế độ học này',
          actionLabel: 'Quay lại',
          onAction: () => NavigationService.pop(),
        ),
      );
    }

    final currentCard = _shuffledCards[_currentIndex];
    final questionText = _showFrontAsQuestion
        ? currentCard.front
        : currentCard.back;
    final questionLabel = _showFrontAsQuestion ? 'Từ vựng' : 'Nghĩa';

    return AppScaffold(
      title: 'Học',
      showBackButton: true,
      onBack: () => NavigationService.pop(),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmallScreen = constraints.maxHeight < 600;
            final spacing = isSmallScreen
                ? AppDimensions.spaceSmall
                : AppDimensions.spaceLarge;
            final padding = isSmallScreen
                ? AppDimensions.paddingMedium
                : AppDimensions.paddingLarge;
            
            // Tính childAspectRatio dựa trên available height
            final availableHeight = constraints.maxHeight;
            final gridHeight = availableHeight * 0.4; // 40% cho grid
            final itemHeight = (gridHeight - AppDimensions.paddingMedium) / 2;
            final itemWidth = (constraints.maxWidth - padding * 2 - AppDimensions.paddingMedium) / 2;
            final childAspectRatio = itemWidth / itemHeight;

            return Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                children: [
                  // Thanh tiến trình
                  QuizProgressBar(
                    currentIndex: _currentIndex,
                    totalCount: _shuffledCards.length,
                    correctCount: _correctCount,
                  ),

                  SizedBox(height: spacing),

                  // Câu hỏi
                  Expanded(
                    flex: 2,
                    child: QuizQuestionWidget(
                      questionText: questionText,
                      questionLabel: questionLabel,
                    ),
                  ),

                  SizedBox(height: isSmallScreen ? AppDimensions.spaceSmall : AppDimensions.spaceLarge),

                  // Hướng dẫn
                  Text(
                    _showFrontAsQuestion ? 'Chọn nghĩa đúng' : 'Chọn từ vựng đúng',
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  SizedBox(height: isSmallScreen ? AppDimensions.spaceSmall : AppDimensions.spaceDefault),

                  // Các đáp án (Grid 2x2)
                  Expanded(
                    flex: 3,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: AppDimensions.paddingMedium,
                        mainAxisSpacing: AppDimensions.paddingMedium,
                        childAspectRatio: childAspectRatio.clamp(1.0, 2.0),
                      ),
                      itemCount: _currentAnswers.length,
                      itemBuilder: (context, index) {
                        return QuizAnswerButton(
                          answerText: _currentAnswers[index],
                          index: index,
                          isSelected: _selectedAnswerIndex == index,
                          isCorrect: _currentAnswers[index] == _correctAnswer,
                          showResult: _showResult,
                          onTap: () => _onAnswerSelected(index),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
