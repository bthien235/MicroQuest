import 'package:microquest/models/card_model.dart';

/// Service quản lý flashcard queue và spaced repetition
class FlashcardQueueService {
  List<CardModel> _cardQueue = [];
  int _masteredCount = 0;
  int _totalUniqueCards = 0;

  /// Khởi tạo queue từ danh sách thẻ
  void initialize(List<CardModel> cards) {
    _cardQueue = List<CardModel>.from(cards);
    _totalUniqueCards = cards.length;
    _masteredCount = 0;
  }

  /// Lấy thẻ hiện tại
  CardModel? get currentCard => _cardQueue.isNotEmpty ? _cardQueue.first : null;

  /// Kiểm tra còn thẻ không
  bool get hasCards => _cardQueue.isNotEmpty;

  /// Lấy số thẻ đã thuộc
  int get masteredCount => _masteredCount;

  /// Lấy tổng số thẻ unique
  int get totalUniqueCards => _totalUniqueCards;

  /// Lấy tiến độ (0.0 - 1.0)
  double get progress => _totalUniqueCards > 0 ? _masteredCount / _totalUniqueCards : 0;

  /// Lấy phần trăm tiến độ
  int get progressPercent => (progress * 100).toInt();

  /// Đánh dấu thẻ đã nhớ - tăng progress
  void markAsRemembered() {
    if (_cardQueue.isEmpty) return;
    _masteredCount++;
    _cardQueue.removeAt(0);
  }

  /// Đánh dấu thẻ chưa nhớ - đưa về cuối queue
  void markAsNotRemembered() {
    if (_cardQueue.isEmpty) return;
    final currentCard = _cardQueue.removeAt(0);
    // Đưa thẻ về cuối queue để lặp lại
    _cardQueue.add(currentCard);
  }

  /// Reset queue về trạng thái ban đầu
  void reset(List<CardModel> cards) {
    initialize(cards);
  }
}
