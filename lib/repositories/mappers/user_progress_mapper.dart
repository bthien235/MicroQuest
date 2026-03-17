import '../../api/dtos/user_dto.dart';
import '../../models/user_progress_model.dart';

/// Mapper to convert UserProgressDto to LessonProgress
/// Handles data transformation from API layer to domain layer
class UserProgressMapper {
  /// Convert UserProgressDto to LessonProgress
  static LessonProgress fromDto(UserProgressDto dto) {
    final data = dto.data;

    return LessonProgress(
      lessonId: dto.lessonId,
      completedCards: data['completedCards'] as int? ?? 0,
      totalCards: data['totalCards'] as int? ?? 0,
      lastStudied: _parseTimestamp(data['lastStudied']),
      masteryLevel: (data['masteryLevel'] as num?)?.toDouble() ?? 0.0,
      xpEarned: data['xpEarned'] as int? ?? 0,
    );
  }

  /// Parse Timestamp to DateTime
  /// Handles Firestore Timestamp objects without importing Firebase
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return DateTime.now();
    if (timestamp is DateTime) return timestamp;
    try {
      // Call toDate() method dynamically
      return (timestamp as dynamic).toDate() as DateTime;
    } catch (e) {
      return DateTime.now();
    }
  }
}
