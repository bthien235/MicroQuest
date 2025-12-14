import '../repositories/user_repository.dart';
import '../api/learning_activity_api.dart';
import '../models/user_model.dart';
import '../models/user_progress_model.dart';
import '../models/enums/user_role.dart';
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

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get user => _user;
  Map<String, LessonProgress> get userProgress => _userProgress;
  Map<String, DateTime> get achievements => _achievements;
  List<UserModel> get allUsers => _allUsers;
  List<bool> get weeklyStreakData => _weeklyStreakData;
  List<DateTime> get streakDates => _streakDates;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Constructor
  UserProvider(this._userRepository, {LearningActivityApi? learningActivityApi})
      : _learningActivityApi = learningActivityApi ?? LearningActivityApi();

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

  @override
  void clearState() {
    _user = null;
    _userProgress = {};
    _achievements = {};
    _allUsers = [];
    _weeklyStreakData = List.filled(7, false);
    _streakDates = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
