import 'dart:math';
import '../../models/card_model.dart';
import '../../models/falling_card_model.dart';

/// Helper class chứa các hằng số và logic tính toán cho Match Game
class MatchGameHelper {
  // Game settings
  static const int columnCount = 4;
  static const double baseFallSpeed = 60;
  static const double maxFallSpeed = 180;
  static const double cardWidth = 90;
  static const double cardHeight = 60;
  static const int maxCardsOnScreen = 8;
  static const double topZoneHeight = 120;
  static const double columnPadding = 10.0;

  final Random _random = Random();

  /// Khởi tạo vị trí các cột
  List<double> initColumnPositions(double screenWidth) {
    final usableWidth = screenWidth - cardWidth - (columnPadding * 2);
    final columnSpacing = usableWidth / (columnCount - 1);

    return List.generate(
      columnCount,
      (i) => columnPadding + (i * columnSpacing),
    );
  }

  /// Tính tốc độ rơi hiện tại dựa trên thời gian còn lại
  double getCurrentFallSpeed(int remainingTime, int gameDuration) {
    if (gameDuration == 0) return baseFallSpeed;
    final timeElapsedRatio = 1 - (remainingTime / gameDuration);
    final speedMultiplier = 1 + (timeElapsedRatio * timeElapsedRatio * 2);
    return (baseFallSpeed * speedMultiplier).clamp(baseFallSpeed, maxFallSpeed);
  }

  /// Lấy vị trí X tiếp theo để spawn thẻ
  double getNextSpawnX({
    required List<double> columnPositions,
    required List<FallingCardModel> fallingCards,
    required int nextColumn,
    required double screenWidth,
    required Function(int) onColumnUpdate,
  }) {
    if (columnPositions.isEmpty) return columnPadding;

    for (int i = 0; i < columnCount; i++) {
      final columnIndex = (nextColumn + i) % columnCount;
      final columnX = columnPositions[columnIndex];
      final hasCardInTopZone = fallingCards.any((card) =>
          !card.shouldRemove &&
          card.y < topZoneHeight &&
          (card.x - columnX).abs() < cardWidth * 0.8);

      if (!hasCardInTopZone) {
        onColumnUpdate((columnIndex + 1) % columnCount);
        final randomOffset = (_random.nextDouble() - 0.5) * 20;
        return (columnX + randomOffset)
            .clamp(5.0, screenWidth - cardWidth - 5);
      }
    }

    final columnX = columnPositions[nextColumn];
    onColumnUpdate((nextColumn + 1) % columnCount);
    return columnX;
  }

  /// Tạo thẻ mới để spawn
  FallingCardModel? createNewCard({
    required List<CardModel> cards,
    required List<PendingCardModel> pendingCards,
    required double x,
    required double y,
    required Function(PendingCardModel) onAddPending,
    required Function(int) onRemovePending,
  }) {
    if (cards.isEmpty) return null;

    final shouldSpawnBack = pendingCards.isNotEmpty &&
        (pendingCards.length >= 2
            ? _random.nextDouble() < 0.7
            : _random.nextBool());

    if (shouldSpawnBack) {
      final pendingIndex = _random.nextInt(pendingCards.length);
      final pending = pendingCards[pendingIndex];
      onRemovePending(pendingIndex);

      return FallingCardModel(
        id: '${pending.pairId}_back',
        pairId: pending.pairId,
        cardId: pending.cardId,
        content: pending.backContent,
        isFront: false,
        x: x,
        y: y,
      );
    } else {
      final card = cards[_random.nextInt(cards.length)];
      final pairId =
          '${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(10000)}';

      onAddPending(PendingCardModel(
        pairId: pairId,
        cardId: card.id,
        backContent: card.back,
      ));

      return FallingCardModel(
        id: '${pairId}_front',
        pairId: pairId,
        cardId: card.id,
        content: card.front,
        isFront: true,
        x: x,
        y: y,
      );
    }
  }

  /// Tính điểm bonus dựa trên vị trí Y
  int calculateHeightBonus(double avgY, double screenHeight) {
    return ((screenHeight - avgY) / screenHeight * 50).round().clamp(0, 50);
  }

  /// Kiểm tra 2 thẻ có match không
  bool isMatch(FallingCardModel first, FallingCardModel second) {
    return first.cardId == second.cardId && first.isFront != second.isFront;
  }

  /// Lấy vị trí Y ngẫu nhiên để spawn
  double getRandomSpawnY() {
    return -cardHeight - _random.nextDouble() * 40;
  }

  /// Kiểm tra tap có trúng thẻ không
  FallingCardModel? getCardAtPosition(
    List<FallingCardModel> cards,
    double tapX,
    double tapY,
  ) {
    for (final card in cards.reversed) {
      if (card.shouldRemove) continue;
      if (tapX >= card.x &&
          tapX <= card.x + cardWidth &&
          tapY >= card.y &&
          tapY <= card.y + cardHeight) {
        return card;
      }
    }
    return null;
  }
}
