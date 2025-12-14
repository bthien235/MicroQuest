import 'package:cloud_firestore/cloud_firestore.dart';

/// DTO cho lesson completion data từ Firestore
class LessonCompletionDto {
  final String lessonId;
  final String lessonTitle;
  final String mode;
  final int score;
  final DateTime completedAt;
  final String? classId;

  LessonCompletionDto({
    required this.lessonId,
    required this.lessonTitle,
    required this.mode,
    required this.score,
    required this.completedAt,
    this.classId,
  });

  /// Create DTO from Firestore map data
  factory LessonCompletionDto.fromMap(Map<String, dynamic> data, String lessonId) {
    return LessonCompletionDto(
      lessonId: lessonId,
      lessonTitle: data['lessonTitle'] as String? ?? '',
      mode: data['mode'] as String? ?? 'flashcard',
      score: data['score'] as int? ?? 0,
      completedAt: (data['completedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      classId: data['classId'] as String?,
    );
  }

  /// Convert to map for Firestore
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'lessonTitle': lessonTitle,
      'mode': mode,
      'score': score,
      'completedAt': Timestamp.fromDate(completedAt),
    };
    if (classId != null) {
      map['classId'] = classId;
    }
    return map;
  }

  @override
  String toString() {
    return 'LessonCompletionDto(lessonId: $lessonId, mode: $mode, score: $score)';
  }
}

/// DTO cho danh sách lesson completions
class LessonCompletionListDto {
  final List<LessonCompletionDto> completions;

  LessonCompletionListDto({required this.completions});

  /// Create from Firestore QuerySnapshot
  factory LessonCompletionListDto.fromQuerySnapshot(QuerySnapshot snapshot) {
    final completions = snapshot.docs.map((doc) {
      return LessonCompletionDto.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    }).toList();
    return LessonCompletionListDto(completions: completions);
  }

  int get count => completions.length;
}
