import '../../api/dtos/class_dto.dart';
import '../../models/class_model.dart';

/// Mapper to convert ClassDataDto to ClassModel
/// Handles data transformation from API layer to domain layer
class ClassMapper {
  /// Convert ClassDataDto to ClassModel
  static ClassModel fromDto(ClassDataDto dto) {
    final data = dto.data;

    return ClassModel(
      id: dto.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      teacherId: data['teacherId'] as String? ?? '',
      teacherName: data['teacherName'] as String? ?? '',
      memberIds: _parseStringList(data['memberIds']),
      lessonIds: _parseStringList(data['lessonIds']),
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      isActive: data['isActive'] as bool? ?? true,
      shareCode: data['shareCode'] as String?,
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

  /// Parse list of strings from Firestore
  static List<String> _parseStringList(dynamic list) {
    if (list == null) return [];
    if (list is List) {
      return list.map((e) => e.toString()).toList();
    }
    return [];
  }
}
