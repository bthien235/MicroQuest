import '../repositories/auth_repository.dart';
import '../models/user_model.dart';
import 'base/base_provider.dart';

/// Provider for authentication state management
/// Extends BaseProvider for consistent state handling
class AuthProvider extends BaseProvider {
  final AuthRepository _authRepository;

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  // Constructor
  AuthProvider(this._authRepository) {
    // Listen to auth state changes (userId stream)
    _authRepository.authStateChanges.listen((userId) {
      if (userId != null) {
        _loadCurrentUser();
      } else {
        _user = null;
        notifyListeners();
      }
    });
  }

  /// Initialize by loading current user
  Future<void> initialize() async {
    await _loadCurrentUser();
  }

  /// Load current user data
  Future<void> _loadCurrentUser() async {
    await executeWithLoadingState(
      () => _authRepository.getCurrentUserData(),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (user) {
        _user = user;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Sign up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final result = await executeWithLoadingState(
      () => _authRepository.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      ),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (user) {
        _user = user;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );

    return result != null;
  }

  /// Sign in with email and password
  Future<bool> signIn({required String email, required String password}) async {
    final result = await executeWithLoadingState(
      () => _authRepository.signInWithEmail(email: email, password: password),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (user) {
        _user = user;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );

    return result != null;
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    final result = await executeWithLoadingState(
      () => _authRepository.signInWithGoogle(),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (user) {
        _user = user;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );

    return result != null;
  }

  /// Sign out
  Future<void> signOut() async {
    await executeWithLoadingState(
      () => _authRepository.signOut(),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _user = null;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _authRepository.sendPasswordResetEmail(email),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Change password for current user
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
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
      () {
        // Create updated user model
        final updatedUser = _user!.copyWith(
          displayName: displayName,
          email: email,
          avatarUrl: avatarUrl ?? _user!.avatarUrl,
        );

        return _authRepository.updateProfile(updatedUser);
      },
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    if (success) {
      // Reload user data to get updated information
      await _loadCurrentUser();
    }

    return success;
  }

  /// Refresh user data
  Future<void> refreshUser() async {
    await _loadCurrentUser();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void clearState() {
    _user = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
