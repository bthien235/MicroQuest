import '../../api/dtos/auth_dto.dart';
import '../../models/user_model.dart';
import '../../models/enums/user_role.dart';

/// Mapper to convert UserDataDto to UserModel
/// Handles data transformation from API layer to domain layer
class UserMapper {
  /// Convert UserDataDto to UserModel
  static UserModel fromDto(UserDataDto dto) {
    final data = dto.rawData;

    return UserModel(
      uid: dto.uid,
      displayName: dto.displayName,
      email: dto.email,
      photoURL: dto.photoURL,
      totalXP: data['totalXP'] as int? ?? 0,
      level: data['level'] as int? ?? 1,
      currentStreak: data['currentStreak'] as int? ?? 0,
      longestStreak: data['longestStreak'] as int? ?? 0,
      lastActiveDate: _parseTimestamp(data['lastActiveDate']),
      createdAt: _parseTimestamp(data['createdAt']),
      achievements: _parseAchievements(data['achievements']),
      savedLessons: _parseSavedLessons(data['savedLessons']),
      role: UserRole.fromString(dto.role),
    );
  }

  /// Parse saved lessons list from Firestore
  static List<String> _parseSavedLessons(dynamic savedLessons) {
    if (savedLessons == null) return [];
    if (savedLessons is! List) return [];
    return savedLessons.cast<String>();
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

  /// Parse achievements map from Firestore
  static Map<String, DateTime> _parseAchievements(dynamic achievements) {
    if (achievements == null) return {};
    if (achievements is! Map) return {};

    final Map<String, DateTime> result = {};
    (achievements as Map<String, dynamic>).forEach((key, value) {
      result[key] = _parseTimestamp(value);
    });

    return result;
  }
}
