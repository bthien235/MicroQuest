import '../../api/dtos/lesson_dto.dart';
import '../../models/lesson_model.dart';
import '../../models/card_model.dart';

/// Mapper to convert LessonDataDto to LessonModel
/// Handles data transformation from API layer to domain layer
class LessonMapper {
  /// Convert LessonDataDto to LessonModel
  static LessonModel fromDto(LessonDataDto dto) {
    final data = dto.data;

    return LessonModel(
      id: dto.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      creatorId: data['creatorId'] as String? ?? '',
      isPublic: data['isPublic'] as bool? ?? false,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      totalCards: data['totalCards'] as int? ?? 0,
      studyCount: data['studyCount'] as int? ?? 0,
      tags: _parseTags(data['tags']),
      shareCode: data['shareCode'] as String?,
    );
  }

  /// Convert CardDataDto to CardModel
  static CardModel cardFromDto(CardDataDto dto) {
    final data = dto.data;

    return CardModel(
      id: dto.id,
      front: data['front'] as String? ?? '',
      back: data['back'] as String? ?? '',
      imageURL: data['imageURL'] as String?,
      order: data['order'] as int? ?? 0,
      difficulty: data['difficulty'] as String? ?? 'easy',
    );
  }

  /// Parse Timestamp to DateTime
  /// Handles Firestore Timestamp objects without importing Firebase
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return DateTime.now();
    // Check if object has toDate() method (Firestore Timestamp)
    if (timestamp is DateTime) return timestamp;
    try {
      // Call toDate() method dynamically
      return (timestamp as dynamic).toDate() as DateTime;
    } catch (e) {
      return DateTime.now();
    }
  }

  /// Parse tags list from Firestore
  static List<String> _parseTags(dynamic tags) {
    if (tags == null) return [];
    if (tags is List) {
      return tags.map((e) => e.toString()).toList();
    }
    return [];
  }
}
