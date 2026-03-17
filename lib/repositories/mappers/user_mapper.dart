import '../../api/dtos/auth_dto.dart';
import '../../api/dtos/user_dto.dart';
import '../../api/dtos/lesson_completion_dto.dart';
import '../../models/user_model.dart';
import '../../models/current_learning_progress_model.dart';
import '../../models/lesson_completion_model.dart';
import '../../models/enums/user_role.dart';
import '../../models/enums/learning_mode.dart';

/// Mapper to convert UserDataDto to UserModel
/// Handles data transformation from API layer to domain layer
class UserMapper {
  /// Convert UserDataDto to UserModel
  /// Tương thích ngược với schema cũ (totalXP, level, currentStreak)
  static UserModel fromDto(UserDataDto dto) {
    final data = dto.rawData;

    // Tương thích ngược: nếu có totalXP thì dùng, không thì dùng xp
    final xp = data['xp'] as int? ?? data['totalXP'] as int? ?? 0;
    
    // Tương thích ngược: nếu có currentStreak thì dùng, không thì dùng streak
    final streak = data['streak'] as int? ?? data['currentStreak'] as int? ?? 0;

    // Tương thích ngược: nếu không có level thì mặc định = 1
    final level = data['level'] as int? ?? 1;

    return UserModel(
      uid: dto.uid,
      displayName: dto.displayName,
      email: dto.email,
      avatarUrl: data['avatarUrl'] as String?,
      level: level,
      xp: xp,
      streak: streak,
      longestStreak: data['longestStreak'] as int? ?? 0,
      lastActiveDate: _parseTimestamp(data['lastActiveDate']),
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
      achievements: _parseAchievements(data['achievements']),
      savedLessons: _parseSavedLessons(data['savedLessons']),
      role: UserRole.fromString(dto.role),
    );
  }

  /// Convert UserModel to Map for Firestore
  /// Chỉ ghi các field theo schema mới
  static Map<String, dynamic> toMap(UserModel model) {
    return {
      'uid': model.uid,
      'email': model.email,
      'displayName': model.displayName,
      'avatarUrl': model.avatarUrl,
      'role': model.role.value,
      'level': model.level,
      'xp': model.xp,
      'streak': model.streak,
      'longestStreak': model.longestStreak,
      'lastActiveDate': model.lastActiveDate,
      'createdAt': model.createdAt,
      'updatedAt': model.updatedAt,
      'savedLessons': model.savedLessons,
      // Không ghi achievements vào đây (dùng subcollection hoặc field riêng)
    };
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

  // ============ Current Learning Progress Mapping ============

  /// Convert CurrentLearningProgressDto to Model
  static CurrentLearningProgressModel? currentLearningProgressFromDto(
    CurrentLearningProgressDto? dto,
  ) {
    if (dto == null || !dto.isValid) return null;

    return CurrentLearningProgressModel(
      lessonId: dto.lessonId,
      lessonTitle: dto.lessonTitle,
      mode: LearningModeExtension.fromJson(dto.mode),
      currentIndex: dto.currentIndex,
      totalCards: dto.totalCards,
      classId: dto.classId,
      startedAt: dto.startedAt,
      updatedAt: dto.updatedAt,
    );
  }

  /// Convert CurrentLearningProgressModel to DTO
  static CurrentLearningProgressDto currentLearningProgressToDto(
    CurrentLearningProgressModel model,
  ) {
    return CurrentLearningProgressDto(
      lessonId: model.lessonId,
      lessonTitle: model.lessonTitle,
      mode: model.mode.toJson(),
      currentIndex: model.currentIndex,
      totalCards: model.totalCards,
      classId: model.classId,
      startedAt: model.startedAt,
      updatedAt: model.updatedAt,
    );
  }

  // ============ Lesson Completion Mapping ============

  /// Convert LessonCompletionDto to Model
  static LessonCompletionModel lessonCompletionFromDto(LessonCompletionDto dto) {
    return LessonCompletionModel(
      lessonId: dto.lessonId,
      lessonTitle: dto.lessonTitle,
      mode: LearningModeExtension.fromJson(dto.mode),
      score: dto.score,
      completedAt: dto.completedAt,
      classId: dto.classId,
    );
  }

  /// Convert LessonCompletionModel to DTO
  static LessonCompletionDto lessonCompletionToDto(LessonCompletionModel model) {
    return LessonCompletionDto(
      lessonId: model.lessonId,
      lessonTitle: model.lessonTitle,
      mode: model.mode.toJson(),
      score: model.score,
      completedAt: model.completedAt,
      classId: model.classId,
    );
  }
}
