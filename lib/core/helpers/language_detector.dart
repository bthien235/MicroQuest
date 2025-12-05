/// Helper phát hiện ngôn ngữ từ văn bản
class LanguageDetector {
  /// Phát hiện ngôn ngữ từ văn bản
  /// Trả về language code (ví dụ: 'en-US', 'vi-VN', 'ja-JP')
  static String detectLanguage(String text) {
    // Kiểm tra từng ký tự để xác định ngôn ngữ
    int vietnameseCount = 0;
    int japaneseCount = 0;
    int chineseCount = 0;
    int koreanCount = 0;
    int thaiCount = 0;
    int arabicCount = 0;
    int cyrillicCount = 0;

    for (int i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);

      // Tiếng Việt (Latin mở rộng với dấu)
      if (_isVietnameseChar(code)) {
        vietnameseCount++;
      }
      // Tiếng Nhật (Hiragana, Katakana, Kanji)
      else if ((code >= 0x3040 && code <= 0x309F) || // Hiragana
          (code >= 0x30A0 && code <= 0x30FF) || // Katakana
          (code >= 0x4E00 && code <= 0x9FFF)) {
        // Kanji/CJK
        japaneseCount++;
      }
      // Tiếng Trung (chỉ CJK, không có Hiragana/Katakana)
      else if (code >= 0x4E00 && code <= 0x9FFF) {
        chineseCount++;
      }
      // Tiếng Hàn (Hangul)
      else if ((code >= 0xAC00 && code <= 0xD7AF) ||
          (code >= 0x1100 && code <= 0x11FF)) {
        koreanCount++;
      }
      // Tiếng Thái
      else if (code >= 0x0E00 && code <= 0x0E7F) {
        thaiCount++;
      }
      // Tiếng Ả Rập
      else if (code >= 0x0600 && code <= 0x06FF) {
        arabicCount++;
      }
      // Tiếng Nga (Cyrillic)
      else if (code >= 0x0400 && code <= 0x04FF) {
        cyrillicCount++;
      }
    }

    // Xác định ngôn ngữ dựa trên số lượng ký tự
    if (vietnameseCount > 0) return 'vi-VN';
    if (japaneseCount > chineseCount && japaneseCount > 0) return 'ja-JP';
    if (chineseCount > japaneseCount && chineseCount > 0) return 'zh-CN';
    if (koreanCount > 0) return 'ko-KR';
    if (thaiCount > 0) return 'th-TH';
    if (arabicCount > 0) return 'ar-SA';
    if (cyrillicCount > 0) return 'ru-RU';

    // Mặc định là tiếng Anh
    return 'en-US';
  }

  /// Kiểm tra ký tự tiếng Việt
  static bool _isVietnameseChar(int code) {
    // Các ký tự tiếng Việt đặc trưng
    const vietnameseChars = [
      // Chữ cái có dấu
      0x00C0, 0x00C1, 0x00C2, 0x00C3, 0x00C8, 0x00C9, 0x00CA, // À Á Â Ã È É Ê
      0x00CC, 0x00CD, 0x00D2, 0x00D3, 0x00D4, 0x00D5, 0x00D9, // Ì Í Ò Ó Ô Õ Ù
      0x00DA, 0x00DD, // Ú Ý
      0x00E0, 0x00E1, 0x00E2, 0x00E3, 0x00E8, 0x00E9, 0x00EA, // à á â ã è é ê
      0x00EC, 0x00ED, 0x00F2, 0x00F3, 0x00F4, 0x00F5, 0x00F9, // ì í ò ó ô õ ù
      0x00FA, 0x00FD, // ú ý
      // Ă, Đ, Ơ, Ư và các biến thể
      0x0102, 0x0103, // Ă ă
      0x0110, 0x0111, // Đ đ
      0x01A0, 0x01A1, // Ơ ơ
      0x01AF, 0x01B0, // Ư ư
      // Các dấu thanh kết hợp
      0x1EA0, 0x1EA1, 0x1EA2, 0x1EA3, 0x1EA4, 0x1EA5, 0x1EA6, 0x1EA7,
      0x1EA8, 0x1EA9, 0x1EAA, 0x1EAB, 0x1EAC, 0x1EAD, 0x1EAE, 0x1EAF,
      0x1EB0, 0x1EB1, 0x1EB2, 0x1EB3, 0x1EB4, 0x1EB5, 0x1EB6, 0x1EB7,
      0x1EB8, 0x1EB9, 0x1EBA, 0x1EBB, 0x1EBC, 0x1EBD, 0x1EBE, 0x1EBF,
      0x1EC0, 0x1EC1, 0x1EC2, 0x1EC3, 0x1EC4, 0x1EC5, 0x1EC6, 0x1EC7,
      0x1EC8, 0x1EC9, 0x1ECA, 0x1ECB, 0x1ECC, 0x1ECD, 0x1ECE, 0x1ECF,
      0x1ED0, 0x1ED1, 0x1ED2, 0x1ED3, 0x1ED4, 0x1ED5, 0x1ED6, 0x1ED7,
      0x1ED8, 0x1ED9, 0x1EDA, 0x1EDB, 0x1EDC, 0x1EDD, 0x1EDE, 0x1EDF,
      0x1EE0, 0x1EE1, 0x1EE2, 0x1EE3, 0x1EE4, 0x1EE5, 0x1EE6, 0x1EE7,
      0x1EE8, 0x1EE9, 0x1EEA, 0x1EEB, 0x1EEC, 0x1EED, 0x1EEE, 0x1EEF,
      0x1EF0, 0x1EF1, 0x1EF2, 0x1EF3, 0x1EF4, 0x1EF5, 0x1EF6, 0x1EF7,
      0x1EF8, 0x1EF9,
    ];
    return vietnameseChars.contains(code);
  }
}
