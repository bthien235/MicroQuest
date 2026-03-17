/// Enum đại diện cho các chế độ học khác nhau trong ứng dụng
enum LearningMode {
  /// Chế độ thẻ ghi nhớ - Lật thẻ để học từ vựng
  flashcard,

  /// Chế độ học - Học với câu hỏi trắc nghiệm
  learn,

  /// Chế độ kiểm tra - Kiểm tra kiến thức
  test,

  /// Chế độ ghép thẻ - Ghép từ với nghĩa đúng
  match,

  /// Chế độ Trò chơi - Chơi game Laser để ghi nhớ
  game,
}

/// Extension methods cho LearningMode enum
extension LearningModeExtension on LearningMode {
  /// Convert enum sang string để lưu trữ hoặc truyền dữ liệu
  String toJson() {
    switch (this) {
      case LearningMode.flashcard:
        return 'flashcard';
      case LearningMode.learn:
        return 'learn';
      case LearningMode.test:
        return 'test';
      case LearningMode.match:
        return 'match';
      case LearningMode.game:
        return 'game';
    }
  }

  /// Lấy tên hiển thị tiếng Việt cho UI
  String get displayName {
    switch (this) {
      case LearningMode.flashcard:
        return 'Thẻ ghi nhớ';
      case LearningMode.learn:
        return 'Học';
      case LearningMode.test:
        return 'Kiểm tra';
      case LearningMode.match:
        return 'Ghép thẻ';
      case LearningMode.game:
        return 'Trò chơi';
    }
  }

  /// Lấy mô tả cho từng chế độ học
  String get description {
    switch (this) {
      case LearningMode.flashcard:
        return 'Lật thẻ để học từ vựng';
      case LearningMode.learn:
        return 'Học với câu hỏi trắc nghiệm';
      case LearningMode.test:
        return 'Kiểm tra kiến thức của bạn';
      case LearningMode.match:
        return 'Ghép từ với nghĩa đúng';
      case LearningMode.game:
        return 'Bắn máy bay để ghi nhớ';
    }
  }

  /// Lấy icon cho từng chế độ học
  int get iconCodePoint {
    switch (this) {
      case LearningMode.flashcard:
        return 0xe238; // Icons.credit_card
      case LearningMode.learn:
        return 0xe80c; // Icons.school
      case LearningMode.test:
        return 0xe8dc; // Icons.quiz
      case LearningMode.match:
        return 0xe30e; // Icons.gamepad
      case LearningMode.game:
        return 0xe55b; // Icons.rocket_launch
    }
  }

  /// Lấy màu cho từng chế độ học (trả về hex color code)
  int get colorValue {
    switch (this) {
      case LearningMode.flashcard:
        return 0xFF6C63FF; // AppColors.primary
      case LearningMode.learn:
        return 0xFF6C63FF; // AppColors.primary
      case LearningMode.test:
        return 0xFFFFA726; // AppColors.warning
      case LearningMode.match:
        return 0xFF42A5F5; // AppColors.info
      case LearningMode.game:
        return 0xFFEF5350; // Red for game
    }
  }

  /// Convert string sang enum
  static LearningMode fromJson(String json) {
    switch (json.toLowerCase()) {
      case 'flashcard':
        return LearningMode.flashcard;
      case 'learn':
        return LearningMode.learn;
      case 'test':
        return LearningMode.test;
      case 'match':
        return LearningMode.match;
      case 'game':
        return LearningMode.game;
      default:
        throw ArgumentError('Unknown learning mode: $json');
    }
  }

  /// Convert từ display name (tiếng Việt) sang enum
  static LearningMode fromDisplayName(String displayName) {
    switch (displayName) {
      case 'Thẻ ghi nhớ':
        return LearningMode.flashcard;
      case 'Học':
        return LearningMode.learn;
      case 'Kiểm tra':
        return LearningMode.test;
      case 'Ghép thẻ':
        return LearningMode.match;
      case 'Trò chơi':
        return LearningMode.game;
      default:
        throw ArgumentError('Unknown display name: $displayName');
    }
  }
}
