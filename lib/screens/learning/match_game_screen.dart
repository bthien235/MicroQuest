import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/card_model.dart';
import '../../providers/match_room_provider.dart';
import 'match_result_screen.dart';

/// ============================================================================
/// OPTIMIZED MATCH GAME SCREEN
/// ============================================================================
/// Các tối ưu đã thực hiện:
/// 1. CustomPainter cho falling cards - tránh rebuild widget tree mỗi frame
/// 2. Timer.periodic thay vì Timer đệ quy - tránh tạo Timer mới liên tục
/// 3. Slot system cho spawn position - O(1) thay vì O(n) loop
/// 4. Tách Header widget riêng - không rebuild theo animation frame
/// 5. Flag shouldRemove thay vì removeWhere nhiều lần - giảm iteration
/// 6. ValueNotifier cho game state - chỉ rebuild phần cần thiết
/// ============================================================================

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
  // ============================================================================
  // TỐI ƯU 6: ValueNotifier cho game state - chỉ rebuild widget cần thiết
  // ============================================================================
  final ValueNotifier<int> _scoreNotifier = ValueNotifier(0);
  final ValueNotifier<int> _matchedPairsNotifier = ValueNotifier(0);
  final ValueNotifier<int> _remainingTimeNotifier = ValueNotifier(0);
  final ValueNotifier<int> _cardCountNotifier = ValueNotifier(0); // Track số thẻ để ẩn waiting message

  // Game state
  final List<FallingCard> _fallingCards = [];
  FallingCard? _firstSelected;
  bool _gameEnded = false;

  // Timers
  Timer? _gameTimer;
  Timer? _spawnTimer;

  // ============================================================================
  // TỐI ƯU 1: AnimationController + CustomPainter
  // Chỉ repaint canvas thay vì rebuild toàn bộ widget tree
  // ============================================================================
  late AnimationController _animationController;

  // Screen size - cache lại để không query mỗi frame
  double _screenWidth = 0;
  double _screenHeight = 0;

  // ============================================================================
  // Round-robin spawn system - phân bố đều khắp màn hình
  // ============================================================================
  static const int _columnCount = 4; // 4 cột để phân bố đều
  int _nextColumn = 0; // Round-robin column index
  List<double> _columnPositions = []; // Vị trí X của mỗi cột

  // Game settings
  static const double _baseFallSpeed = 60;
  static const double _maxFallSpeed = 180;
  static const double _cardWidth = 90; // Giảm width để fit 4 cột
  static const double _cardHeight = 60;
  static const int _maxCardsOnScreen = 8;
  static const double _topZoneHeight = 120; // Vùng top để check collision

  final Random _random = Random();
  final List<_PendingCard> _pendingCards = [];

  @override
  void initState() {
    super.initState();
    _remainingTimeNotifier.value = widget.gameDuration;

    // ============================================================================
    // TỐI ƯU 1: Dùng AnimationController để drive animation
    // addListener sẽ trigger repaint của CustomPainter
    // ============================================================================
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

  /// Khởi tạo vị trí X cho mỗi cột - phân bố đều khắp màn hình
  void _initColumnPositions() {
    final padding = 10.0;
    final usableWidth = _screenWidth - _cardWidth - (padding * 2);
    final columnSpacing = usableWidth / (_columnCount - 1);
    
    _columnPositions = List.generate(
      _columnCount,
      (i) => padding + (i * columnSpacing),
    );
  }

  void _startTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTimeNotifier.value > 0) {
        _remainingTimeNotifier.value--;
      } else {
        _endGame();
      }
    });
  }

  // ============================================================================
  // TỐI ƯU 2: Timer.periodic thay vì Timer đệ quy
  // Tránh tạo Timer object mới mỗi lần spawn
  // ============================================================================
  void _startSpawnTimer() {
    // Spawn mỗi 1 giây (trung bình của 0.8-1.5s)
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (_gameEnded) {
        timer.cancel();
        return;
      }

      final activeCards = _fallingCards.where((c) => !c.shouldRemove).length;
      if (activeCards < _maxCardsOnScreen) {
        _spawnSingleCard();
        // Spawn thẻ thứ 2 với 50% xác suất
        if (activeCards < _maxCardsOnScreen - 1 && _random.nextBool()) {
          _spawnSingleCard();
        }
      }
    });
  }

  // ============================================================================
  // Round-robin spawn - phân bố đều khắp màn hình
  // ============================================================================
  double _getNextSpawnX() {
    if (_columnPositions.isEmpty) return 10;
    
    // Tìm cột không có thẻ ở top zone, bắt đầu từ _nextColumn
    for (int i = 0; i < _columnCount; i++) {
      final columnIndex = (_nextColumn + i) % _columnCount;
      final columnX = _columnPositions[columnIndex];
      
      // Kiểm tra xem cột này có thẻ ở top zone không
      final hasCardInTopZone = _fallingCards.any((card) =>
          !card.shouldRemove &&
          card.y < _topZoneHeight &&
          (card.x - columnX).abs() < _cardWidth * 0.8);
      
      if (!hasCardInTopZone) {
        // Cập nhật next column cho lần spawn tiếp theo
        _nextColumn = (columnIndex + 1) % _columnCount;
        
        // Thêm một chút random offset để không quá cứng nhắc
        final randomOffset = (_random.nextDouble() - 0.5) * 20;
        return (columnX + randomOffset).clamp(5.0, _screenWidth - _cardWidth - 5);
      }
    }
    
    // Nếu tất cả cột đều có thẻ, chọn cột tiếp theo theo round-robin
    final columnX = _columnPositions[_nextColumn];
    _nextColumn = (_nextColumn + 1) % _columnCount;
    return columnX;
  }

  void _spawnSingleCard() {
    if (_gameEnded || widget.cards.isEmpty || _screenWidth == 0) return;
    if (_columnPositions.isEmpty) return;

    final x = _getNextSpawnX();
    final y = -_cardHeight - _random.nextDouble() * 40;

    // ============================================================================
    // Cân bằng spawn front/back:
    // - Nếu pending >= 2: ưu tiên spawn back (70%)
    // - Nếu pending == 1: 50/50
    // - Nếu pending == 0: spawn front
    // ============================================================================
    final shouldSpawnBack = _pendingCards.isNotEmpty &&
        (_pendingCards.length >= 2 ? _random.nextDouble() < 0.7 : _random.nextBool());

    if (shouldSpawnBack) {
      final pendingIndex = _random.nextInt(_pendingCards.length);
      final pending = _pendingCards[pendingIndex];

      _fallingCards.add(FallingCard(
        id: '${pending.pairId}_back',
        pairId: pending.pairId,
        cardId: pending.cardId,
        content: pending.backContent,
        isFront: false,
        x: x,
        y: y,
      ));

      _pendingCards.removeAt(pendingIndex);
    } else {
      final card = widget.cards[_random.nextInt(widget.cards.length)];
      final pairId =
          '${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(10000)}';

      _fallingCards.add(FallingCard(
        id: '${pairId}_front',
        pairId: pairId,
        cardId: card.id,
        content: card.front,
        isFront: true,
        x: x,
        y: y,
      ));

      _pendingCards.add(_PendingCard(
        pairId: pairId,
        cardId: card.id,
        backContent: card.back,
      ));
    }
    
    // Cập nhật card count để ẩn waiting message
    _cardCountNotifier.value = _fallingCards.length;
  }

  double _getCurrentFallSpeed() {
    if (widget.gameDuration == 0) return _baseFallSpeed;
    final timeElapsedRatio =
        1 - (_remainingTimeNotifier.value / widget.gameDuration);
    final speedMultiplier = 1 + (timeElapsedRatio * timeElapsedRatio * 2);
    return (_baseFallSpeed * speedMultiplier).clamp(_baseFallSpeed, _maxFallSpeed);
  }

  // ============================================================================
  // TỐI ƯU 5: Đánh dấu flag shouldRemove thay vì removeWhere nhiều lần
  // Chỉ cleanup 1 lần cuối mỗi frame
  // ============================================================================
  void _updateGame() {
    if (_gameEnded) return;

    final currentSpeed = _getCurrentFallSpeed();
    final deltaTime = 0.016; // ~60fps

    // Cập nhật vị trí và đánh dấu thẻ cần xóa
    for (final card in _fallingCards) {
      if (card.shouldRemove) continue;

      card.y += currentSpeed * deltaTime;

      // Đánh dấu thẻ chạm đáy
      if (card.y > _screenHeight) {
        card.shouldRemove = true;
        if (_firstSelected?.id == card.id) {
          _firstSelected = null;
        }
      }
    }

    // ============================================================================
    // TỐI ƯU 5: Cleanup 1 lần duy nhất cuối frame
    // ============================================================================
    _fallingCards.removeWhere((c) => c.shouldRemove);
  }

  void _onCardTap(FallingCard tappedCard) {
    if (_gameEnded || tappedCard.isMatched || tappedCard.shouldRemove) return;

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

  void _checkMatch(FallingCard first, FallingCard second) {
    final isMatch =
        first.cardId == second.cardId && first.isFront != second.isFront;

    if (isMatch) {
      first.isMatched = true;
      second.isMatched = true;
      first.isSelected = false;

      _matchedPairsNotifier.value++;
      final avgY = (first.y + second.y) / 2;
      final heightBonus =
          ((_screenHeight - avgY) / _screenHeight * 50).round();
      _scoreNotifier.value += 100 + heightBonus.clamp(0, 50);

      if (widget.isMultiplayer) {
        context.read<MatchRoomProvider>().updateScore(
              score: _scoreNotifier.value,
              matchedPairs: _matchedPairsNotifier.value,
              isFinished: false,
            );
      }

      // Đánh dấu xóa sau delay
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

          // Khởi tạo column positions nếu chưa có
          if (_columnPositions.isEmpty) {
            _initColumnPositions();
          }

          return Stack(
            children: [
              // Background - static, không rebuild
              const _BackgroundWidget(),

              // ================================================================
              // TỐI ƯU 1: AnimatedBuilder + CustomPainter cho falling cards
              // Chỉ repaint canvas, không rebuild widget tree
              // ================================================================
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _FallingCardsPainter(
                      cards: _fallingCards,
                      onCardTap: _onCardTap,
                    ),
                    size: Size(_screenWidth, _screenHeight),
                    child: _buildTapDetector(),
                  );
                },
              ),

              // ================================================================
              // TỐI ƯU 4: Header widget tách riêng với ValueListenableBuilder
              // Chỉ rebuild khi giá trị thay đổi, không theo animation frame
              // ================================================================
              _GameHeader(
                remainingTimeNotifier: _remainingTimeNotifier,
                scoreNotifier: _scoreNotifier,
                matchedPairsNotifier: _matchedPairsNotifier,
                gameDuration: widget.gameDuration,
              ),

              // Waiting message - dùng ValueListenableBuilder để ẩn khi có thẻ
              ValueListenableBuilder<int>(
                valueListenable: _cardCountNotifier,
                builder: (context, cardCount, _) {
                  if (cardCount == 0 && !_gameEnded) {
                    return _buildWaitingMessage();
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          );
        },
      ),
    );
  }

  /// Widget để detect tap trên cards
  Widget _buildTapDetector() {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (details) {
        final tapX = details.localPosition.dx;
        final tapY = details.localPosition.dy;

        // Tìm thẻ được tap (từ trên xuống để ưu tiên thẻ phía trên)
        for (final card in _fallingCards.reversed) {
          if (card.shouldRemove) continue;

          if (tapX >= card.x &&
              tapX <= card.x + _cardWidth &&
              tapY >= card.y &&
              tapY <= card.y + _cardHeight) {
            _onCardTap(card);
            break;
          }
        }
      },
      child: const SizedBox.expand(),
    );
  }

  Widget _buildWaitingMessage() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        decoration: BoxDecoration(
          color: AppColors.cardBackground.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app, color: AppColors.info, size: 48),
            SizedBox(height: AppDimensions.spaceDefault),
            Text('Nhấn 2 thẻ cùng cặp để ghép!', style: AppTextStyles.body1),
          ],
        ),
      ),
    );
  }
}

// ==============================================================================
// TỐI ƯU 4: Header widget tách riêng - không rebuild theo animation frame
// ==============================================================================
class _GameHeader extends StatelessWidget {
  final ValueNotifier<int> remainingTimeNotifier;
  final ValueNotifier<int> scoreNotifier;
  final ValueNotifier<int> matchedPairsNotifier;
  final int gameDuration;

  const _GameHeader({
    required this.remainingTimeNotifier,
    required this.scoreNotifier,
    required this.matchedPairsNotifier,
    required this.gameDuration,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Timer - chỉ rebuild khi time thay đổi
            ValueListenableBuilder<int>(
              valueListenable: remainingTimeNotifier,
              builder: (context, remainingTime, _) {
                final isLowTime = remainingTime <= 10;
                return _HeaderItem(
                  icon: Icons.timer,
                  iconColor: isLowTime ? AppColors.error : AppColors.info,
                  text: _formatTime(remainingTime),
                  textColor:
                      isLowTime ? AppColors.error : AppColors.textPrimary,
                  backgroundColor: isLowTime
                      ? AppColors.error.withValues(alpha: 0.3)
                      : AppColors.cardBackground.withValues(alpha: 0.9),
                );
              },
            ),

            // Score - chỉ rebuild khi score thay đổi
            ValueListenableBuilder<int>(
              valueListenable: scoreNotifier,
              builder: (context, score, _) {
                return _HeaderItem(
                  icon: Icons.star,
                  iconColor: AppColors.warning,
                  text: '$score',
                  textColor: AppColors.textPrimary,
                  backgroundColor: AppColors.cardBackground.withValues(alpha: 0.9),
                );
              },
            ),

            // Matched pairs - chỉ rebuild khi matched thay đổi
            ValueListenableBuilder<int>(
              valueListenable: matchedPairsNotifier,
              builder: (context, matchedPairs, _) {
                return _HeaderItem(
                  icon: Icons.check_circle,
                  iconColor: AppColors.success,
                  text: '$matchedPairs',
                  textColor: AppColors.success,
                  backgroundColor: AppColors.cardBackground.withValues(alpha: 0.9),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}

class _HeaderItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;
  final Color backgroundColor;

  const _HeaderItem({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: AppDimensions.iconMedium),
          const SizedBox(width: AppDimensions.spaceSmall),
          Text(text, style: AppTextStyles.heading3.copyWith(color: textColor)),
        ],
      ),
    );
  }
}

// ==============================================================================
// Background widget - static, chỉ paint 1 lần
// ==============================================================================
class _BackgroundWidget extends StatelessWidget {
  const _BackgroundWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryBackground,
            AppColors.info.withValues(alpha: 0.05),
            AppColors.primaryBackground,
          ],
        ),
      ),
      child: CustomPaint(
        painter: _StarsPainter(),
        size: MediaQuery.of(context).size,
      ),
    );
  }
}

// ==============================================================================
// TỐI ƯU 1: CustomPainter cho falling cards
// Vẽ trực tiếp lên canvas thay vì tạo widget cho mỗi thẻ
// ==============================================================================
class _FallingCardsPainter extends CustomPainter {
  final List<FallingCard> cards;
  final Function(FallingCard) onCardTap;

  static const double cardWidth = 90; // Đồng bộ với _cardWidth
  static const double cardHeight = 60; // Đồng bộ với _cardHeight

  _FallingCardsPainter({
    required this.cards,
    required this.onCardTap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final card in cards) {
      if (card.shouldRemove) continue;
      _drawCard(canvas, card);
    }
  }

  void _drawCard(Canvas canvas, FallingCard card) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(card.x, card.y, cardWidth, cardHeight),
      const Radius.circular(AppDimensions.radiusMedium),
    );

    // Xác định màu
    Color cardColor;
    if (card.isWrong) {
      cardColor = AppColors.error;
    } else if (card.isMatched) {
      cardColor = AppColors.success;
    } else if (card.isSelected) {
      cardColor = AppColors.warning;
    } else {
      cardColor = card.isFront ? AppColors.info : AppColors.success;
    }

    // Vẽ shadow
    final shadowPaint = Paint()
      ..color = cardColor.withValues(alpha: 0.4)
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        (card.isSelected || card.isWrong) ? 15 : 8,
      );
    canvas.drawRRect(rect, shadowPaint);

    // Vẽ gradient background
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          cardColor.withValues(alpha: 0.9),
          cardColor.withValues(alpha: 0.7),
        ],
      ).createShader(rect.outerRect);
    canvas.drawRRect(rect, gradientPaint);

    // Vẽ border
    final borderPaint = Paint()
      ..color = (card.isSelected || card.isWrong)
          ? cardColor
          : cardColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (card.isSelected || card.isWrong) ? 3 : 1;
    canvas.drawRRect(rect, borderPaint);

    // Vẽ text
    _drawText(
      canvas,
      card.isFront ? 'Từ' : 'Nghĩa',
      Offset(card.x + cardWidth / 2, card.y + 12),
      10,
      AppColors.textPrimary.withValues(alpha: 0.7),
    );

    _drawText(
      canvas,
      card.content,
      Offset(card.x + cardWidth / 2, card.y + cardHeight / 2 + 5),
      14,
      AppColors.textPrimary,
      fontWeight: FontWeight.bold,
      maxWidth: cardWidth - 16,
    );

    // Vẽ check icon nếu matched
    if (card.isMatched) {
      final iconPaint = Paint()..color = AppColors.textPrimary;
      canvas.drawCircle(
        Offset(card.x + cardWidth / 2, card.y + cardHeight - 12),
        8,
        iconPaint,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize,
    Color color, {
    FontWeight fontWeight = FontWeight.normal,
    double? maxWidth,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '...',
    );

    textPainter.layout(maxWidth: maxWidth ?? double.infinity);
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _FallingCardsPainter oldDelegate) => true;
}

// ==============================================================================
// Stars background painter - static
// ==============================================================================
class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    final random = Random(42); // Fixed seed

    for (int i = 0; i < 50; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5 + 0.5;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==============================================================================
// TỐI ƯU 5: FallingCard với flag shouldRemove
// Đánh dấu thay vì xóa ngay - giảm số lần iterate list
// ==============================================================================
class FallingCard {
  final String id;
  final String pairId;
  final String cardId;
  final String content;
  final bool isFront;
  double x;
  double y;
  bool isSelected = false;
  bool isMatched = false;
  bool isWrong = false;
  bool shouldRemove = false; // Flag để đánh dấu cần xóa

  FallingCard({
    required this.id,
    required this.pairId,
    required this.cardId,
    required this.content,
    required this.isFront,
    required this.x,
    required this.y,
  });
}

class _PendingCard {
  final String pairId;
  final String cardId;
  final String backContent;

  _PendingCard({
    required this.pairId,
    required this.cardId,
    required this.backContent,
  });
}
