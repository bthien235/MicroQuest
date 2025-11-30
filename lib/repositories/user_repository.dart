import '../api/user_api.dart';
import '../api/auth_api.dart';
import '../models/user_model.dart';
import '../models/user_progress_model.dart';
import '../models/enums/user_role.dart';
import '../models/level_config_model.dart';
import 'mappers/user_mapper.dart';
import 'mappers/user_progress_mapper.dart';
import 'validators/user_validator.dart';
import '../core/errors/error_handler.dart';
import 'level_repository.dart';

/// Repository for user operations
/// Contains business logic and validation
/// No Firebase imports - uses DTOs from API layer
class UserRepository {
  final UserApi _userApi;
  final AuthApi _authApi;
  final LevelRepository _levelRepository;

  UserRepository(
    this._userApi, {
    AuthApi? authApi,
    LevelRepository? levelRepository,
  })  : _authApi = authApi ?? AuthApi(),
        _levelRepository = levelRepository ?? LevelRepository();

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

  /// Update user info (Admin only)
  Future<void> updateUserInfo({
    required String uid,
    required String displayName,
    String? avatarUrl,
    required int level,
    required int xp,
    required int streak,
    required int longestStreak,
  }) async {
    try {
      UserValidator.validateUserId(uid);

      final userData = {
        'displayName': displayName,
        'level': level,
        'xp': xp,
        'streak': streak,
        'longestStreak': longestStreak,
      };

      if (avatarUrl != null && avatarUrl.isNotEmpty) {
        userData['avatarUrl'] = avatarUrl;
      }

      await _userApi.updateUserProfile(uid, userData);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _authApi.sendPasswordResetEmail(email);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Update user XP and recalculate level based on level config
  /// deltaXp: số XP cần thêm (có thể âm để trừ XP)
  Future<void> updateUserXpAndLevel(String uid, int deltaXp) async {
    try {
      UserValidator.validateUserId(uid);

      // Lấy thông tin user hiện tại
      final user = await getUserById(uid);
      if (user == null) {
        throw Exception('User không tồn tại');
      }

      // Tính XP mới
      int newXp = user.xp + deltaXp;
      if (newXp < 0) newXp = 0; // XP không được âm

      // Lấy danh sách level configs
      final levels = await _levelRepository.getAllLevels();
      if (levels.isEmpty) {
        throw Exception('Chưa có cấu hình level nào trong hệ thống');
      }

      // Tính level mới dựa trên XP
      final newLevel = _levelRepository.calculateLevelFromXp(newXp, levels);

      // Cập nhật XP và level vào Firestore
      await _userApi.updateUserProfile(uid, {
        'xp': newXp,
        'level': newLevel,
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Tính level từ XP (helper method)
  Future<int> calculateLevelFromXp(int xp) async {
    try {
      final levels = await _levelRepository.getAllLevels();
      if (levels.isEmpty) return 1;
      return _levelRepository.calculateLevelFromXp(xp, levels);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Lấy thông tin level tiếp theo
  Future<LevelConfigModel?> getNextLevel(int currentLevel) async {
    try {
      final levels = await _levelRepository.getAllLevels();
      return _levelRepository.getNextLevel(currentLevel, levels);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Tính XP cần để lên level tiếp theo
  Future<int?> getXpToNextLevel(int currentXp, int currentLevel) async {
    try {
      final levels = await _levelRepository.getAllLevels();
      return _levelRepository.getXpToNextLevel(currentXp, currentLevel, levels);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }
}
