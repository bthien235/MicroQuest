import '../repositories/user_repository.dart';
import '../models/user_model.dart';
import '../models/user_progress_model.dart';
import 'base/base_provider.dart';

/// Provider for user state management
/// Extends BaseProvider for consistent state handling
class UserProvider extends BaseProvider {
  final UserRepository _userRepository;

  UserModel? _user;
  Map<String, LessonProgress> _userProgress = {};
  Map<String, DateTime> _achievements = {};

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get user => _user;
  Map<String, LessonProgress> get userProgress => _userProgress;
  Map<String, DateTime> get achievements => _achievements;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Constructor
  UserProvider(this._userRepository);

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
    String? photoURL,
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
        photoURL: photoURL,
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

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void clearState() {
    _user = null;
    _userProgress = {};
    _achievements = {};
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
