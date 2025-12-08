/// Model đại diện cho thẻ đang rơi trong game Match
class FallingCardModel {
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
  bool shouldRemove = false;

  FallingCardModel({
    required this.id,
    required this.pairId,
    required this.cardId,
    required this.content,
    required this.isFront,
    required this.x,
    required this.y,
  });
}

/// Model cho thẻ đang chờ spawn (mặt sau)
class PendingCardModel {
  final String pairId;
  final String cardId;
  final String backContent;

  PendingCardModel({
    required this.pairId,
    required this.cardId,
    required this.backContent,
  });
}
