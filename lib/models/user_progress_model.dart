class UserProgressModel {
  final Map<String, LessonProgress> lessons;
  final Map<String, CardStats> cardStats;

  UserProgressModel({
    required this.lessons,
    required this.cardStats,
  });
}

class LessonProgress {
  final String lessonId;
  final int completedCards;
  final int totalCards;
  final DateTime lastStudied;
  final double masteryLevel;
  final int xpEarned;

  LessonProgress({
    required this.lessonId,
    required this.completedCards,
    required this.totalCards,
    required this.lastStudied,
    required this.masteryLevel,
    required this.xpEarned,
  });
}

class CardStats {
  final String cardId;
  final String lessonId;
  final int correctCount;
  final int incorrectCount;
  final DateTime lastReviewed;
  final DateTime nextReviewDate;
  final double easeFactor;

  CardStats({
    required this.cardId,
    required this.lessonId,
    required this.correctCount,
    required this.incorrectCount,
    required this.lastReviewed,
    required this.nextReviewDate,
    required this.easeFactor,
  });
}
