import 'enums/learning_mode.dart';

/// Model lưu tiến độ học tập hiện tại của user
/// Dùng để hiển thị Current Lesson Card trên HomeScreen
class CurrentLearningProgressModel {
  final String lessonId;
  final String lessonTitle;
  final LearningMode mode;
  final int currentIndex;
  final int totalCards;
  final String? classId; // ID của lớp học chứa lesson (null nếu không thuộc lớp nào)
  final DateTime startedAt;
  final DateTime updatedAt;

  CurrentLearningProgressModel({
    required this.lessonId,
    required this.lessonTitle,
    required this.mode,
    required this.currentIndex,
    required this.totalCards,
    this.classId,
    required this.startedAt,
    required this.updatedAt,
  });

  /// Tính phần trăm tiến độ
  double get progressPercent {
    if (totalCards == 0) return 0;
    return currentIndex / totalCards;
  }

  /// Kiểm tra đã hoàn thành chưa
  bool get isCompleted => currentIndex >= totalCards;

  /// Kiểm tra lesson có thuộc lớp học không
  bool get belongsToClass => classId != null && classId!.isNotEmpty;

  /// Copy with updated fields
  CurrentLearningProgressModel copyWith({
    String? lessonId,
    String? lessonTitle,
    LearningMode? mode,
    int? currentIndex,
    int? totalCards,
    String? classId,
    DateTime? startedAt,
    DateTime? updatedAt,
  }) {
    return CurrentLearningProgressModel(
      lessonId: lessonId ?? this.lessonId,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      mode: mode ?? this.mode,
      currentIndex: currentIndex ?? this.currentIndex,
      totalCards: totalCards ?? this.totalCards,
      classId: classId ?? this.classId,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'CurrentLearningProgressModel(lessonId: $lessonId, classId: $classId, mode: ${mode.toJson()}, progress: $currentIndex/$totalCards)';
  }
}
