import '../../core/errors/app_exception.dart';

/// Validator cho TestRoom
class TestRoomValidator {
  /// Validate cấu hình test
  static void validateTestConfig({
    required int questionCount,
    required int timePerQuestion,
    required int totalCards,
  }) {
    if (questionCount < 1) {
      throw ValidationException('Số câu hỏi phải lớn hơn 0');
    }
    if (questionCount > totalCards) {
      throw ValidationException(
        'Số câu hỏi không được vượt quá số thẻ ($totalCards)',
      );
    }
    if (timePerQuestion < 5) {
      throw ValidationException('Thời gian mỗi câu phải ít nhất 5 giây');
    }
    if (timePerQuestion > 300) {
      throw ValidationException('Thời gian mỗi câu tối đa 300 giây');
    }
  }

  /// Validate mã phòng
  static void validateRoomCode(String code) {
    if (code.isEmpty) {
      throw ValidationException('Vui lòng nhập mã phòng');
    }
    if (code.length != 6) {
      throw ValidationException('Mã phòng phải có 6 ký tự');
    }
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      throw ValidationException('Mã phòng chỉ chứa số');
    }
  }

  /// Validate số lượng thẻ tối thiểu
  static void validateMinCards(int totalCards) {
    if (totalCards < 4) {
      throw ValidationException('Cần ít nhất 4 thẻ để tạo bài kiểm tra');
    }
  }
}
