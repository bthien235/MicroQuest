import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/card_model.dart';
import '../../providers/test_room_provider.dart';
import '../../widgets/common/app_scaffold.dart';
import '../../widgets/learning/quiz_answer_button.dart';
import 'test_result_screen.dart';

/// Màn hình làm bài kiểm tra
class TestQuestionScreen extends StatefulWidget {
  final List<CardModel> cards;
  final int questionCount;
  final int timePerQuestion;
  final bool isMultiplayer;

  const TestQuestionScreen({
    super.key,
    required this.cards,
    required this.questionCount,
    required this.timePerQuestion,
    this.isMultiplayer = false,
  });

  @override
  State<TestQuestionScreen> createState() => _TestQuestionScreenState();
}

class _TestQuestionScreenState extends State<TestQuestionScreen> {
  final Random _random = Random();
  
  late List<CardModel> _questions;
  late List<String> _currentAnswers;
  late String _correctAnswer;
  late bool _showFrontAsQuestion;
  
  int _currentIndex = 0;
  int _correctCount = 0;
  int _score = 0;
  int? _selectedAnswerIndex;
  bool _showResult = false;
  bool _isCorrect = false;
  
  Timer? _timer;
  int _timeLeft = 0;

  @override
  void initState() {
    super.initState();
    _initializeTest();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initializeTest() {
    // Shuffle and take required number of questions
    final shuffled = List<CardModel>.from(widget.cards)..shuffle(_random);
    _questions = shuffled.take(widget.questionCount).toList();
    _currentIndex = 0;
    _correctCount = 0;
    _score = 0;
    _generateQuestion();
    _startTimer();
  }

  void _startTimer() {
    _timeLeft = widget.timePerQuestion;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _onTimeUp();
      }
    });
  }

  void _onTimeUp() {
    if (_showResult) return;
    setState(() {
      _showResult = true;
      _isCorrect = false;
    });
    Future.delayed(const Duration(milliseconds: 1000), _nextQuestion);
  }

  void _generateQuestion() {
    if (_currentIndex >= _questions.length) return;

    final currentCard = _questions[_currentIndex];
    _showFrontAsQuestion = _random.nextBool();
    _correctAnswer = _showFrontAsQuestion ? currentCard.back : currentCard.front;

    final wrongAnswers = _generateWrongAnswers(currentCard);
    _currentAnswers = [_correctAnswer, ...wrongAnswers]..shuffle(_random);

    _selectedAnswerIndex = null;
    _showResult = false;
  }

  List<String> _generateWrongAnswers(CardModel currentCard) {
    final otherCards = widget.cards
        .where((card) => card.id != currentCard.id)
        .toList()
      ..shuffle(_random);

    final wrongAnswers = <String>[];
    for (final card in otherCards) {
      if (wrongAnswers.length >= 3) break;
      final answer = _showFrontAsQuestion ? card.back : card.front;
      if (!wrongAnswers.contains(answer) && answer != _correctAnswer) {
        wrongAnswers.add(answer);
      }
    }

    while (wrongAnswers.length < 3) {
      wrongAnswers.add('---');
    }

    return wrongAnswers;
  }

  void _onAnswerSelected(int index) {
    if (_showResult) return;

    _timer?.cancel();
    
    setState(() {
      _selectedAnswerIndex = index;
      _isCorrect = _currentAnswers[index] == _correctAnswer;
      _showResult = true;

      if (_isCorrect) {
        _correctCount++;
        // Score based on time left
        _score += 100 + (_timeLeft * 10);
      }
    });

    // Update score in multiplayer mode
    if (widget.isMultiplayer) {
      context.read<TestRoomProvider>().updateScore(
        score: _score,
        correctAnswers: _correctCount,
        totalAnswers: _currentIndex + 1,
        isFinished: _currentIndex >= _questions.length - 1,
      );
    }

    Future.delayed(const Duration(milliseconds: 1200), _nextQuestion);
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _generateQuestion();
      });
      _startTimer();
    } else {
      _showResults();
    }
  }

  void _showResults() {
    _timer?.cancel();
    
    if (widget.isMultiplayer) {
      context.read<TestRoomProvider>().finishTest();
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TestResultScreen(
          correctCount: _correctCount,
          totalCount: _questions.length,
          score: _score,
          isMultiplayer: widget.isMultiplayer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentCard = _questions[_currentIndex];
    final questionText = _showFrontAsQuestion ? currentCard.front : currentCard.back;

    return AppScaffold(
      title: 'Kiểm tra',
      showBackButton: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            children: [
              _buildProgressAndTimer(),
              const SizedBox(height: AppDimensions.spaceLarge),
              _buildQuestionCard(questionText),
              const SizedBox(height: AppDimensions.spaceLarge),
              Text(
                _showFrontAsQuestion ? 'Chọn nghĩa đúng' : 'Chọn từ vựng đúng',
                style: AppTextStyles.body2,
              ),
              const SizedBox(height: AppDimensions.spaceDefault),
              Expanded(child: _buildAnswerGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressAndTimer() {
    final progress = (_currentIndex + 1) / _questions.length;
    
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Câu ${_currentIndex + 1}/${_questions.length}',
              style: AppTextStyles.body1,
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMedium,
                vertical: AppDimensions.paddingSmall,
              ),
              decoration: BoxDecoration(
                color: _timeLeft <= 5 ? AppColors.error : AppColors.primary,
                borderRadius: BorderRadius.circular(AppDimensions.radiusCircular),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer,
                    color: AppColors.textPrimary,
                    size: AppDimensions.iconSmall,
                  ),
                  const SizedBox(width: AppDimensions.spaceXSmall),
                  Text(
                    '$_timeLeft',
                    style: AppTextStyles.button,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.borderLight,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 8,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        Text(
          'Điểm: $_score',
          style: AppTextStyles.body2.copyWith(color: AppColors.success),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(String questionText) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Text(
            _showFrontAsQuestion ? 'Từ vựng' : 'Nghĩa',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppDimensions.spaceSmall),
          Text(
            questionText,
            style: AppTextStyles.heading2,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppDimensions.paddingMedium,
        mainAxisSpacing: AppDimensions.paddingMedium,
        childAspectRatio: 1.5,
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
    );
  }
}
