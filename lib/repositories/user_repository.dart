import '../api/user_api.dart';
import '../models/user_model.dart';
import '../models/user_progress_model.dart';
import '../models/enums/user_role.dart';
import 'mappers/user_mapper.dart';
import 'mappers/user_progress_mapper.dart';
import 'validators/user_validator.dart';
import '../core/errors/error_handler.dart';

/// Repository for user operations
/// Contains business logic and validation
/// No Firebase imports - uses DTOs from API layer
class UserRepository {
  final UserApi _userApi;

  UserRepository(this._userApi);

  /// Get user by ID
  Future<UserModel?> getUserById(String uid) async {
    try {
      UserValidator.validateUserId(uid);

      final userDto = await _userApi.getUserById(uid);

      // Check if user exists
      if (userDto.uid.isEmpty) {
        return null;
      }

      return UserMapper.fromDto(userDto);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get current user
  Future<UserModel?> getCurrentUser() async {
    try {
      final userDto = await _userApi.getCurrentUserData();

      // Check if user exists
      if (userDto.uid.isEmpty) {
        return null;
      }

      return UserMapper.fromDto(userDto);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Update user profile
  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String email,
    String? avatarUrl,
  }) async {
    try {
      // Validate input
      UserValidator.validateUserId(uid);

      final userData = {'displayName': displayName, 'email': email};

      if (avatarUrl != null) {
        userData['avatarUrl'] = avatarUrl;
      }

      await _userApi.updateUserProfile(uid, userData);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Update user XP and level
  Future<void> updateUserXP(String uid, int xpToAdd) async {
    try {
      UserValidator.validateUserId(uid);
      UserValidator.validateXP(xpToAdd);

      await _userApi.updateUserXP(uid, xpToAdd);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Update user streak
  Future<void> updateUserStreak(String uid) async {
    try {
      UserValidator.validateUserId(uid);
      await _userApi.updateUserStreak(uid);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Add achievement to user
  Future<void> addAchievement(String uid, String achievementId) async {
    try {
      UserValidator.validateUserId(uid);
      UserValidator.validateAchievementId(achievementId);

      await _userApi.addAchievement(uid, achievementId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get user achievements
  Future<Map<String, DateTime>> getUserAchievements(String uid) async {
    try {
      UserValidator.validateUserId(uid);

      final achievementsDto = await _userApi.getUserAchievements(uid);

      // Convert achievements map to DateTime
      final Map<String, DateTime> result = {};
      achievementsDto.achievements.forEach((key, value) {
        if (value is DateTime) {
          result[key] = value;
        }
      });

      return result;
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get user progress for a lesson
  Future<LessonProgress?> getUserProgress(String uid, String lessonId) async {
    try {
      UserValidator.validateUserId(uid);
      UserValidator.validateLessonId(lessonId);

      final progressDto = await _userApi.getUserProgress(uid, lessonId);

      // Check if progress exists
      if (progressDto.lessonId.isEmpty) {
        return null;
      }

      return UserProgressMapper.fromDto(progressDto);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Update user progress for a lesson
  Future<void> updateUserProgress({
    required String uid,
    required String lessonId,
    required int completedCards,
    required int totalCards,
    required double masteryLevel,
    required int xpEarned,
  }) async {
    try {
      // Validate input
      UserValidator.validateUpdateUserProgress(
        uid: uid,
        lessonId: lessonId,
        completedCards: completedCards,
        totalCards: totalCards,
        masteryLevel: masteryLevel,
        xpEarned: xpEarned,
      );

      final progressData = {
        'completedCards': completedCards,
        'totalCards': totalCards,
        'masteryLevel': masteryLevel,
        'xpEarned': xpEarned,
        'lastStudied': DateTime.now(),
      };

      await _userApi.updateUserProgress(uid, lessonId, progressData);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get all user progress
  Future<Map<String, LessonProgress>> getAllUserProgress(String uid) async {
    try {
      UserValidator.validateUserId(uid);

      final progressListDto = await _userApi.getAllUserProgress(uid);
      final Map<String, LessonProgress> progressMap = {};

      for (var progressDto in progressListDto.progressList) {
        final lessonProgress = UserProgressMapper.fromDto(progressDto);
        progressMap[progressDto.lessonId] = lessonProgress;
      }

      return progressMap;
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get multiple users by IDs
  Future<List<UserModel>> getUsersByIds(List<String> userIds) async {
    try {
      if (userIds.isEmpty) {
        return [];
      }

      // Validate all user IDs
      for (final uid in userIds) {
        UserValidator.validateUserId(uid);
      }

      final userDtoList = await _userApi.getUsersByIds(userIds);
      return userDtoList.map((dto) => UserMapper.fromDto(dto)).toList();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Search users
  Future<List<UserModel>> searchUsers(String searchTerm) async {
    try {
      if (searchTerm.isEmpty) {
        return [];
      }

      final userDtoList = await _userApi.searchUsers(searchTerm);
      return userDtoList.map((dto) => UserMapper.fromDto(dto)).toList();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Add lesson to user's saved lessons
  Future<void> addSavedLesson(String uid, String lessonId) async {
    try {
      UserValidator.validateUserId(uid);
      UserValidator.validateLessonId(lessonId);

      await _userApi.addSavedLesson(uid, lessonId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Remove lesson from user's saved lessons
  Future<void> removeSavedLesson(String uid, String lessonId) async {
    try {
      UserValidator.validateUserId(uid);
      UserValidator.validateLessonId(lessonId);

      await _userApi.removeSavedLesson(uid, lessonId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get user's saved lesson IDs
  Future<List<String>> getSavedLessonIds(String uid) async {
    try {
      UserValidator.validateUserId(uid);
      return await _userApi.getSavedLessonIds(uid);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get all users (Admin only)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final userDtoList = await _userApi.getAllUsers();
      return userDtoList.map((dto) => UserMapper.fromDto(dto)).toList();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Update user role (Admin only)
  Future<void> updateUserRole(String uid, UserRole role) async {
    try {
      UserValidator.validateUserId(uid);
      await _userApi.updateUserRole(uid, role.value);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }
}
