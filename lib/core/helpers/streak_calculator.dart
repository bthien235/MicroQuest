/// Helper tính streak (chuỗi ngày)
class StreakCalculator {
  /// Cập nhật streak dựa trên lastActiveDate
  /// 
  /// Logic:
  /// - Nếu lastActiveDate null → streak=1, longest=max(longest,1)
  /// - Nếu cùng ngày (diffDays=0) → giữ nguyên streak
  /// - Nếu liên tiếp (diffDays=1) → streak++, longest=max(longest,streak)
  /// - Nếu gián đoạn (diffDays>1) → streak=1, longest=max(longest,1)
  static StreakResult updateStreak({
    required DateTime? lastActiveDate,
    required int currentStreak,
    required int longestStreak,
  }) {
    final today = _getDateOnly(DateTime.now());

    // Chưa có lịch sử → bắt đầu streak mới
    if (lastActiveDate == null) {
      return StreakResult(
        newStreak: 1,
        newLongest: longestStreak > 1 ? longestStreak : 1,
        newLastActive: today,
      );
    }

    final lastActive = _getDateOnly(lastActiveDate);
    final diffDays = today.difference(lastActive).inDays;

    if (diffDays == 0) {
      // Cùng ngày → giữ nguyên
      return StreakResult(
        newStreak: currentStreak,
        newLongest: longestStreak,
        newLastActive: today,
      );
    } else if (diffDays == 1) {
      // Liên tiếp → tăng streak
      final newStreak = currentStreak + 1;
      return StreakResult(
        newStreak: newStreak,
        newLongest: newStreak > longestStreak ? newStreak : longestStreak,
        newLastActive: today,
      );
    } else {
      // Gián đoạn → reset streak
      return StreakResult(
        newStreak: 1,
        newLongest: longestStreak,
        newLastActive: today,
      );
    }
  }

  /// Lấy ngày (bỏ giờ phút giây)
  static DateTime _getDateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

/// Kết quả tính streak
class StreakResult {
  final int newStreak;
  final int newLongest;
  final DateTime newLastActive;

  StreakResult({
    required this.newStreak,
    required this.newLongest,
    required this.newLastActive,
  });
}
