import 'enums/learning_mode.dart';

/// Model lưu trạng thái hoàn thành lesson của user
/// Một lesson được tính là hoàn thành khi:
/// - Flashcard: hoàn thành 100% thẻ
/// - Quiz (learn): đạt 100% điểm
class LessonCompletionModel {
  final String lessonId;
  final String lessonTitle;
  final LearningMode mode;
  final int score; // Điểm đạt được (0-100)
  final DateTime completedAt;
  final String? classId; // ID của class chứa lesson (null nếu học riêng)

  LessonCompletionModel({
    required this.lessonId,
    required this.lessonTitle,
    required this.mode,
    required this.score,
    required this.completedAt,
    this.classId,
  });

  /// Kiểm tra lesson có được tính là hoàn thành không
  /// - Flashcard: hoàn thành = true (đã học hết)
  /// - Quiz: score >= 100 mới tính hoàn thành
  bool get isCompleted {
    switch (mode) {
      case LearningMode.flashcard:
        return score >= 100; // Flashcard hoàn thành khi học hết 100%
      case LearningMode.learn:
        return score >= 100; // Quiz phải đạt 100% mới tính hoàn thành
      case LearningMode.test:
      case LearningMode.match:
      case LearningMode.game:
        return score >= 100;
    }
  }

  /// Copy with updated fields
  LessonCompletionModel copyWith({
    String? lessonId,
    String? lessonTitle,
    LearningMode? mode,
    int? score,
    DateTime? completedAt,
    String? classId,
  }) {
    return LessonCompletionModel(
      lessonId: lessonId ?? this.lessonId,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      mode: mode ?? this.mode,
      score: score ?? this.score,
      completedAt: completedAt ?? this.completedAt,
      classId: classId ?? this.classId,
    );
  }

  @override
  String toString() {
    return 'LessonCompletionModel(lessonId: $lessonId, mode: ${mode.toJson()}, score: $score, isCompleted: $isCompleted)';
  }
}
