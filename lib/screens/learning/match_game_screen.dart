import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/helpers/match_game_helper.dart';
import '../../models/card_model.dart';
import '../../models/falling_card_model.dart';
import '../../providers/match_room_provider.dart';
import '../../widgets/learning/match_game/falling_cards_painter.dart';
import '../../widgets/learning/match_game/match_game_background.dart';
import '../../widgets/learning/match_game/match_game_header.dart';
import '../../widgets/learning/match_game/match_game_pause_menu.dart';
import '../../widgets/learning/match_game/match_game_waiting_message.dart';
import 'match_result_screen.dart';

class MatchGameScreen extends StatefulWidget {
  final List<CardModel> cards;
  final int cardCount;
  final int gameDuration;
  final bool isMultiplayer;

  const MatchGameScreen({
    super.key,
    required this.cards,
    required this.cardCount,
    required this.gameDuration,
    this.isMultiplayer = false,
  });

  @override
  State<MatchGameScreen> createState() => _MatchGameScreenState();
}

class _MatchGameScreenState extends State<MatchGameScreen>
    with SingleTickerProviderStateMixin {
  // Helper
  final MatchGameHelper _gameHelper = MatchGameHelper();

  // Notifiers
  final ValueNotifier<int> _scoreNotifier = ValueNotifier(0);
  final ValueNotifier<int> _matchedPairsNotifier = ValueNotifier(0);
  final ValueNotifier<int> _remainingTimeNotifier = ValueNotifier(0);
  final ValueNotifier<int> _cardCountNotifier = ValueNotifier(0);

  // Game state
  final List<FallingCardModel> _fallingCards = [];
  final List<PendingCardModel> _pendingCards = [];
  FallingCardModel? _firstSelected;
  bool _gameEnded = false;
  bool _isPaused = false;

  // Timers
  Timer? _gameTimer;
  Timer? _spawnTimer;

  // Animation
  late AnimationController _animationController;

  // Screen layout
  double _screenWidth = 0;
  double _screenHeight = 0;

  // Spawn system
  int _nextColumn = 0;
  List<double> _columnPositions = [];

  @override
  void initState() {
    super.initState();
    _remainingTimeNotifier.value = widget.gameDuration;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_updateGame);

    _animationController.repeat();
    _startTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initColumnPositions();
      _spawnSingleCard();
      _spawnSingleCard();
      _startSpawnTimer();
    });
  }

  void _initColumnPositions() {
    _columnPositions = _gameHelper.initColumnPositions(_screenWidth);
  }

  // === Pause Logic ===
  void _togglePause() {
    if (_gameEnded) return;

    setState(() {
      _isPaused = !_isPaused;
    });

    if (_isPaused) {
      _pauseGame();
    } else {
      _resumeGame();
    }
  }

  void _pauseGame() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _animationController.stop();
  }

  void _resumeGame() {
    _startTimer();
    _startSpawnTimer();
    _animationController.repeat();
  }

  void _restartGame() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();

    setState(() {
      _isPaused = false;
      _gameEnded = false;
      _fallingCards.clear();
      _pendingCards.clear();
      _firstSelected = null;
      _scoreNotifier.value = 0;
      _matchedPairsNotifier.value = 0;
      _remainingTimeNotifier.value = widget.gameDuration;
      _cardCountNotifier.value = 0;
    });

    _startTimer();
    _startSpawnTimer();
    _animationController.repeat();

    Future.delayed(Duration.zero, () {
      _spawnSingleCard();
      _spawnSingleCard();
    });
  }

  // === Timer Logic ===
  void _startTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTimeNotifier.value > 0) {
        _remainingTimeNotifier.value--;
      } else {
        _endGame();
      }
    });
  }

  void _startSpawnTimer() {
    _spawnTimer?.cancel();
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (_gameEnded || _isPaused) return;

      final activeCards = _fallingCards.where((c) => !c.shouldRemove).length;
      if (activeCards < MatchGameHelper.maxCardsOnScreen) {
        _spawnSingleCard();
        if (activeCards < MatchGameHelper.maxCardsOnScreen - 1) {
          _spawnSingleCard();
        }
      }
    });
  }

  // === Spawn Logic ===
  void _spawnSingleCard() {
    if (_gameEnded || widget.cards.isEmpty || _screenWidth == 0) return;
    if (_columnPositions.isEmpty) return;

    final x = _gameHelper.getNextSpawnX(
      columnPositions: _columnPositions,
      fallingCards: _fallingCards,
      nextColumn: _nextColumn,
      screenWidth: _screenWidth,
      onColumnUpdate: (newColumn) => _nextColumn = newColumn,
    );
    final y = _gameHelper.getRandomSpawnY();

    final newCard = _gameHelper.createNewCard(
      cards: widget.cards,
      pendingCards: _pendingCards,
      x: x,
      y: y,
      onAddPending: (pending) => _pendingCards.add(pending),
      onRemovePending: (index) => _pendingCards.removeAt(index),
    );

    if (newCard != null) {
      _fallingCards.add(newCard);
      _cardCountNotifier.value = _fallingCards.length;
    }
  }

  // === Game Update Logic ===
  void _updateGame() {
    if (_gameEnded || _isPaused) return;

    final currentSpeed = _gameHelper.getCurrentFallSpeed(
      _remainingTimeNotifier.value,
      widget.gameDuration,
    );
    const deltaTime = 0.016;

    for (final card in _fallingCards) {
      if (card.shouldRemove) continue;
      card.y += currentSpeed * deltaTime;
      if (card.y > _screenHeight) {
        card.shouldRemove = true;
        if (_firstSelected?.id == card.id) {
          _firstSelected = null;
        }
      }
    }
    _fallingCards.removeWhere((c) => c.shouldRemove);
  }

  // === Card Interaction ===
  void _onCardTap(FallingCardModel tappedCard) {
    if (_gameEnded ||
        _isPaused ||
        tappedCard.isMatched ||
        tappedCard.shouldRemove) {
      return;
    }

    if (_firstSelected == null) {
      _firstSelected = tappedCard;
      tappedCard.isSelected = true;
    } else if (_firstSelected!.id == tappedCard.id) {
      _firstSelected!.isSelected = false;
      _firstSelected = null;
    } else {
      _checkMatch(_firstSelected!, tappedCard);
    }
  }

  void _checkMatch(FallingCardModel first, FallingCardModel second) {
    final isMatch = _gameHelper.isMatch(first, second);

    if (isMatch) {
      first.isMatched = true;
      second.isMatched = true;
      first.isSelected = false;

      _matchedPairsNotifier.value++;
      final avgY = (first.y + second.y) / 2;
      final heightBonus = _gameHelper.calculateHeightBonus(avgY, _screenHeight);
      _scoreNotifier.value += 100 + heightBonus;

      if (widget.isMultiplayer) {
        context.read<MatchRoomProvider>().updateScore(
              score: _scoreNotifier.value,
              matchedPairs: _matchedPairsNotifier.value,
              isFinished: false,
            );
      }

      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          first.shouldRemove = true;
          second.shouldRemove = true;
        }
      });
    } else {
      first.isSelected = false;
      first.isWrong = true;
      second.isWrong = true;

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          first.isWrong = false;
          second.isWrong = false;
        }
      });
    }
    _firstSelected = null;
  }

  // === End Game ===
  void _endGame() {
    if (_gameEnded) return;
    _gameEnded = true;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _animationController.stop();

    if (widget.isMultiplayer) {
      context.read<MatchRoomProvider>().updateScore(
            score: _scoreNotifier.value,
            matchedPairs: _matchedPairsNotifier.value,
            isFinished: true,
          );
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => MatchResultScreen(
          score: _scoreNotifier.value,
          matchedPairs: _matchedPairsNotifier.value,
          totalPairs: _matchedPairsNotifier.value,
          timeUsed: widget.gameDuration - _remainingTimeNotifier.value,
          isMultiplayer: widget.isMultiplayer,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _animationController.dispose();
    _scoreNotifier.dispose();
    _matchedPairsNotifier.dispose();
    _remainingTimeNotifier.dispose();
    _cardCountNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: LayoutBuilder(
        builder: (context, constraints) {
          _screenWidth = constraints.maxWidth;
          _screenHeight = constraints.maxHeight;

          if (_columnPositions.isEmpty) {
            _initColumnPositions();
          }

          return Stack(
            children: [
              const MatchGameBackground(),
              _buildGameLayer(),
              MatchGameHeader(
                remainingTimeNotifier: _remainingTimeNotifier,
                scoreNotifier: _scoreNotifier,
                matchedPairsNotifier: _matchedPairsNotifier,
                onPauseTap: _togglePause,
              ),
              _buildWaitingMessageLayer(),
              if (_isPaused) _buildPauseMenuLayer(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGameLayer() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return CustomPaint(
          painter: FallingCardsPainter(cards: _fallingCards),
          size: Size(_screenWidth, _screenHeight),
          child: _buildTapDetector(),
        );
      },
    );
  }

  Widget _buildTapDetector() {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (details) {
        if (_isPaused) return;
        final tapX = details.localPosition.dx;
        final tapY = details.localPosition.dy;

        final tappedCard = _gameHelper.getCardAtPosition(
          _fallingCards,
          tapX,
          tapY,
        );
        if (tappedCard != null) {
          _onCardTap(tappedCard);
        }
      },
      child: const SizedBox.expand(),
    );
  }

  Widget _buildWaitingMessageLayer() {
    return ValueListenableBuilder<int>(
      valueListenable: _cardCountNotifier,
      builder: (context, cardCount, _) {
        if (cardCount == 0 && !_gameEnded && !_isPaused) {
          return const MatchGameWaitingMessage();
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildPauseMenuLayer() {
    return MatchGamePauseMenu(
      onResume: _togglePause,
      onRestart: _restartGame,
      onExit: () => Navigator.of(context).pop(),
    );
  }
}
