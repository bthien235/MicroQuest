/// Validator cho phòng match
class MatchRoomValidator {
  /// Validate số thẻ tối thiểu
  static void validateMinCards(int totalCards) {
    if (totalCards < 4) {
      throw Exception('Cần ít nhất 4 thẻ để chơi ghép thẻ');
    }
  }

  /// Validate cấu hình game
  static void validateGameConfig({
    required int cardCount,
    required int gameDuration,
    required int totalCards,
  }) {
    if (cardCount < 4) {
      throw Exception('Số cặp thẻ phải từ 4 trở lên');
    }
    if (cardCount > totalCards) {
      throw Exception('Số cặp thẻ không được vượt quá $totalCards');
    }
    if (gameDuration < 30) {
      throw Exception('Thời gian chơi phải từ 30 giây trở lên');
    }
    if (gameDuration > 300) {
      throw Exception('Thời gian chơi không được quá 5 phút');
    }
  }

  /// Validate mã phòng
  static void validateRoomCode(String code) {
    if (code.isEmpty) {
      throw Exception('Vui lòng nhập mã phòng');
    }
    if (code.length != 6) {
      throw Exception('Mã phòng phải có 6 ký tự');
    }
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      throw Exception('Mã phòng chỉ chứa số');
    }
  }
}
