import 'dart:async';
import '../repositories/user_repository.dart';
import '../api/learning_activity_api.dart';
import '../models/user_model.dart';
import '../models/user_progress_model.dart';
import '../models/current_learning_progress_model.dart';
import '../models/lesson_completion_model.dart';
import '../models/enums/user_role.dart';
import '../models/enums/learning_mode.dart';
import 'base/base_provider.dart';

/// Provider for user state management
/// Extends BaseProvider for consistent state handling
class UserProvider extends BaseProvider {
  final UserRepository _userRepository;
  final LearningActivityApi _learningActivityApi;

  UserModel? _user;
  Map<String, LessonProgress> _userProgress = {};
  Map<String, DateTime> _achievements = {};
  List<UserModel> _allUsers = []; // Danh sách tất cả users (cho admin)
  List<bool> _weeklyStreakData = List.filled(7, false); // Streak data cho tuần hiện tại
  List<DateTime> _streakDates = []; // Các ngày có streak trong tháng
  CurrentLearningProgressModel? _currentLearningProgress; // Tiến độ học tập hiện tại
  List<LessonCompletionModel> _lessonCompletions = []; // Danh sách lesson đã hoàn thành
  Map<String, bool> _lessonCompletionStatus = {}; // Cache trạng thái hoàn thành

  bool _isLoading = false;
  String? _errorMessage;

  // Realtime stream subscriptions
  StreamSubscription<Map<String, dynamic>>? _userStreamSubscription;
  StreamSubscription<List<LessonCompletionModel>>? _lessonCompletionsStreamSubscription;
  StreamSubscription<dynamic>? _todayActivityStreamSubscription;
  String? _currentListeningUid; // Track uid đang listen để tránh duplicate
  bool _streakUpdatedToday = false; // Trạng thái streak hôm nay

  // Getters
  UserModel? get user => _user;
  Map<String, LessonProgress> get userProgress => _userProgress;
  Map<String, DateTime> get achievements => _achievements;
  List<UserModel> get allUsers => _allUsers;
  List<bool> get weeklyStreakData => _weeklyStreakData;
  List<DateTime> get streakDates => _streakDates;
  CurrentLearningProgressModel? get currentLearningProgress => _currentLearningProgress;
  bool get hasCurrentLearning => _currentLearningProgress != null;
  List<LessonCompletionModel> get lessonCompletions => _lessonCompletions;
  Map<String, bool> get lessonCompletionStatus => _lessonCompletionStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get streakUpdatedToday => _streakUpdatedToday;

  // Constructor
  UserProvider(this._userRepository, {LearningActivityApi? learningActivityApi})
      : _learningActivityApi = learningActivityApi ?? LearningActivityApi();

  // ============ Realtime Listeners ============

  /// Start listening to user data changes (streak, xp, level, currentLearningProgress)
  /// Call this once after login with user's uid
  void startListeningToUserChanges(String uid) {
    if (uid.isEmpty) return;
    
    // Nếu đã đang listen uid này rồi thì không cần listen lại
    if (_currentListeningUid == uid) return;
    
    // Cancel subscriptions cũ nếu có
    stopListening();
    
    _currentListeningUid = uid;

    // Listen to user document changes (streak, xp, level, currentLearningProgress)
    _userStreamSubscription = _userRepository.getUserStreamWithProgress(uid).listen(
      (result) async {
        final userModel = result['user'] as UserModel?;
        final progress = result['currentLearningProgress'] as CurrentLearningProgressModel?;
        
        if (userModel != null) {
          // Kiểm tra streak có thay đổi không để refresh weekly data
          final streakChanged = _user != null && _user!.streak != userModel.streak;
          
          // Kiểm tra XP có thay đổi không để sync level
          final xpChanged = _user != null && _user!.xp != userModel.xp;
          
          _user = userModel;
          _currentLearningProgress = progress;
          notifyListeners();
          
          // Nếu streak thay đổi, refresh weekly streak data
          if (streakChanged) {
            fetchWeeklyStreakData(uid);
          }
          
          // Nếu XP thay đổi, sync level để đảm bảo realtime
          if (xpChanged) {
            await syncUserLevel();
          }
        }
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );

    // Listen to lesson completions changes
    _lessonCompletionsStreamSubscription = _userRepository.getLessonCompletionsStream(uid).listen(
      (completions) {
        _lessonCompletions = completions;
        // Cập nhật cache
        _lessonCompletionStatus.clear();
        for (final completion in completions) {
          _lessonCompletionStatus[completion.lessonId] = completion.isCompleted;
        }
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );

    // Listen to today's activity changes (streakUpdatedToday)
    _todayActivityStreamSubscription = _learningActivityApi.getTodayActivityStream(uid).listen(
      (activity) {
        final newStreakUpdatedToday = activity?.streakUpdatedToday ?? false;
        if (_streakUpdatedToday != newStreakUpdatedToday) {
          _streakUpdatedToday = newStreakUpdatedToday;
          // Cập nhật weekly streak data khi streakUpdatedToday thay đổi
          if (newStreakUpdatedToday) {
            fetchWeeklyStreakData(uid);
          }
          notifyListeners();
        }
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  /// Stop listening to realtime changes
  void stopListening() {
    _userStreamSubscription?.cancel();
    _userStreamSubscription = null;
    _lessonCompletionsStreamSubscription?.cancel();
    _lessonCompletionsStreamSubscription = null;
    _todayActivityStreamSubscription?.cancel();
    _todayActivityStreamSubscription = null;
    _currentListeningUid = null;
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }

  /// Fetch current user
  Future<void> fetchCurrentUser() async {
    await executeWithLoadingState(
      () => _userRepository.getCurrentUser(),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (user) {
        _user = user;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Fetch user by ID
  Future<void> fetchUserById(String uid) async {
    await executeWithLoadingState(
      () => _userRepository.getUserById(uid),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (user) {
        _user = user;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Update user profile
  Future<bool> updateProfile({
    required String displayName,
    required String email,
    String? avatarUrl,
  }) async {
    if (_user == null) {
      _errorMessage = 'User not loaded';
      notifyListeners();
      return false;
    }

    bool success = false;
    await executeWithLoadingState<void>(
      () => _userRepository.updateProfile(
        uid: _user!.uid,
        displayName: displayName,
        email: email,
        avatarUrl: avatarUrl,
      ),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    if (success) {
      await fetchCurrentUser();
    }
    return success;
  }

  /// Update user XP
  Future<bool> updateUserXP(int xpToAdd) async {
    if (_user == null) return false;

    bool success = false;
    await executeWithLoadingState<void>(
      () => _userRepository.updateUserXP(_user!.uid, xpToAdd),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    if (success) {
      await fetchCurrentUser();
    }
    return success;
  }

  /// Sync user level based on current XP
  /// Gọi khi cần đồng bộ level với XP thực tế
  Future<bool> syncUserLevel() async {
    if (_user == null) return false;

    try {
      final updated = await _userRepository.syncUserLevel(_user!.uid);
      if (updated) {
        await fetchCurrentUser();
      }
      return updated;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update user progress for a lesson
  Future<bool> updateUserProgress({
    required String lessonId,
    required int completedCards,
    required int totalCards,
    required double masteryLevel,
    required int xpEarned,
  }) async {
    if (_user == null) return false;

    bool success = false;
    await executeWithLoadingState<void>(
      () => _userRepository.updateUserProgress(
        uid: _user!.uid,
        lessonId: lessonId,
        completedCards: completedCards,
        totalCards: totalCards,
        masteryLevel: masteryLevel,
        xpEarned: xpEarned,
      ),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _userProgress[lessonId] = LessonProgress(
          lessonId: lessonId,
          completedCards: completedCards,
          totalCards: totalCards,
          lastStudied: DateTime.now(),
          masteryLevel: masteryLevel,
          xpEarned: xpEarned,
        );
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Fetch all user progress
  Future<void> fetchAllUserProgress() async {
    if (_user == null) return;

    await executeWithLoadingState(
      () => _userRepository.getAllUserProgress(_user!.uid),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (progress) {
        _userProgress = progress;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Get multiple users by IDs
  Future<List<UserModel>> getUsersByIds(List<String> userIds) async {
    return await executeWithLoading(
          () => _userRepository.getUsersByIds(userIds),
          onError: (error) => _errorMessage = error,
        ) ??
        [];
  }

  /// Search users
  Future<List<UserModel>> searchUsers(String searchTerm) async {
    return await executeWithLoading(
          () => _userRepository.searchUsers(searchTerm),
          onError: (error) => _errorMessage = error,
        ) ??
        [];
  }

  /// Get all users (Admin only)
  Future<void> getAllUsers() async {
    await executeWithLoadingState(
      () => _userRepository.getAllUsers(),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (users) {
        _allUsers = users;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Update user role (Admin only)
  Future<void> updateUserRole(String uid, UserRole role) async {
    await executeWithLoadingState<void>(
      () => _userRepository.updateUserRole(uid, role),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        // Cập nhật role trong danh sách local
        final index = _allUsers.indexWhere((u) => u.uid == uid);
        if (index != -1) {
          _allUsers[index] = _allUsers[index].copyWith(role: role);
        }
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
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
    await executeWithLoadingState<void>(
      () => _userRepository.updateUserInfo(
        uid: uid,
        displayName: displayName,
        avatarUrl: avatarUrl,
        level: level,
        xp: xp,
        streak: streak,
        longestStreak: longestStreak,
      ),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        // Cập nhật thông tin trong danh sách local
        final index = _allUsers.indexWhere((u) => u.uid == uid);
        if (index != -1) {
          _allUsers[index] = _allUsers[index].copyWith(
            displayName: displayName,
            avatarUrl: avatarUrl,
            level: level,
            xp: xp,
            streak: streak,
            longestStreak: longestStreak,
          );
        }
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await executeWithLoadingState<void>(
      () => _userRepository.sendPasswordResetEmail(email),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) => _errorMessage = null,
      onError: (error) => _errorMessage = error,
    );
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Fetch weekly streak data for a user by uid
  Future<void> fetchWeeklyStreakData(String uid) async {
    if (uid.isEmpty) return;

    try {
      _weeklyStreakData = await _learningActivityApi.getWeeklyStreakData(uid);
      _streakDates = await _learningActivityApi.getMonthlyStreakDates(uid);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Fetch streak dates for a specific month/year
  Future<List<DateTime>> fetchStreakDatesForMonth(String uid, int year, int month) async {
    if (uid.isEmpty) return [];

    try {
      return await _learningActivityApi.getMonthlyStreakDates(uid, year: year, month: month);
    } catch (e) {
      _errorMessage = e.toString();
      return [];
    }
  }

  // ============ Current Learning Progress ============

  /// Fetch current learning progress
  Future<void> fetchCurrentLearningProgress(String uid) async {
    if (uid.isEmpty) return;

    try {
      _currentLearningProgress = await _userRepository.getCurrentLearningProgress(uid);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Save current learning progress (khi bắt đầu học)
  Future<bool> saveCurrentLearningProgress({
    required String uid,
    required String lessonId,
    required String lessonTitle,
    required LearningMode mode,
    required int currentIndex,
    required int totalCards,
    String? classId,
  }) async {
    if (uid.isEmpty) return false;

    bool success = false;
    await executeWithLoadingState<void>(
      () => _userRepository.saveCurrentLearningProgress(
        uid: uid,
        lessonId: lessonId,
        lessonTitle: lessonTitle,
        mode: mode,
        currentIndex: currentIndex,
        totalCards: totalCards,
        classId: classId,
      ),
      onStart: () {},
      onComplete: () {},
      onSuccess: (_) {
        _currentLearningProgress = CurrentLearningProgressModel(
          lessonId: lessonId,
          lessonTitle: lessonTitle,
          mode: mode,
          currentIndex: currentIndex,
          totalCards: totalCards,
          classId: classId,
          startedAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Update current learning progress index (khi đang học)
  Future<bool> updateCurrentLearningProgressIndex(
    String uid,
    int currentIndex,
  ) async {
    if (uid.isEmpty || _currentLearningProgress == null) return false;

    try {
      await _userRepository.updateCurrentLearningProgressIndex(uid, currentIndex);
      _currentLearningProgress = _currentLearningProgress!.copyWith(
        currentIndex: currentIndex,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear current learning progress (khi hoàn thành)
  Future<bool> clearCurrentLearningProgress(String uid) async {
    if (uid.isEmpty) return false;

    try {
      await _userRepository.clearCurrentLearningProgress(uid);
      _currentLearningProgress = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ============ Lesson Completion ============

  /// Save lesson completion (khi hoàn thành một mode học)
  Future<bool> saveLessonCompletion({
    required String uid,
    required String lessonId,
    required String lessonTitle,
    required LearningMode mode,
    required int score,
    String? classId,
  }) async {
    if (uid.isEmpty) return false;

    bool success = false;
    await executeWithLoadingState<void>(
      () => _userRepository.saveLessonCompletion(
        uid: uid,
        lessonId: lessonId,
        lessonTitle: lessonTitle,
        mode: mode,
        score: score,
        classId: classId,
      ),
      onStart: () {},
      onComplete: () {},
      onSuccess: (_) {
        // Cập nhật cache
        _lessonCompletionStatus[lessonId] = _isCompletionValid(mode, score);
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Kiểm tra completion có hợp lệ không
  bool _isCompletionValid(LearningMode mode, int score) {
    switch (mode) {
      case LearningMode.flashcard:
        return score >= 100;
      case LearningMode.learn:
        return score >= 100; // Quiz phải 100%
      default:
        return score >= 100;
    }
  }

  /// Fetch all lesson completions
  Future<void> fetchAllLessonCompletions(String uid) async {
    if (uid.isEmpty) return;

    try {
      _lessonCompletions = await _userRepository.getAllLessonCompletions(uid);
      // Cập nhật cache
      _lessonCompletionStatus.clear();
      for (final completion in _lessonCompletions) {
        _lessonCompletionStatus[completion.lessonId] = completion.isCompleted;
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Fetch lesson completions by classId
  Future<List<LessonCompletionModel>> fetchLessonCompletionsByClass(
    String uid,
    String classId,
  ) async {
    if (uid.isEmpty) return [];

    try {
      final completions = await _userRepository.getLessonCompletionsByClass(uid, classId);
      // Cập nhật cache
      for (final completion in completions) {
        _lessonCompletionStatus[completion.lessonId] = completion.isCompleted;
      }
      notifyListeners();
      return completions;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Check if lesson is completed (from cache or fetch)
  Future<bool> isLessonCompleted(String uid, String lessonId) async {
    // Check cache first
    if (_lessonCompletionStatus.containsKey(lessonId)) {
      return _lessonCompletionStatus[lessonId]!;
    }

    // Fetch from repository
    try {
      final isCompleted = await _userRepository.isLessonCompleted(uid, lessonId);
      _lessonCompletionStatus[lessonId] = isCompleted;
      return isCompleted;
    } catch (e) {
      return false;
    }
  }

  /// Get completion status for a lesson (sync, from cache only)
  bool? getLessonCompletionStatus(String lessonId) {
    return _lessonCompletionStatus[lessonId];
  }

  @override
  void clearState() {
    stopListening(); // Stop realtime listeners
    _user = null;
    _userProgress = {};
    _achievements = {};
    _allUsers = [];
    _weeklyStreakData = List.filled(7, false);
    _streakDates = [];
    _currentLearningProgress = null;
    _lessonCompletions = [];
    _lessonCompletionStatus = {};
    _streakUpdatedToday = false;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
