import '../api/auth_api.dart';
import '../models/user_model.dart';
import 'mappers/user_mapper.dart';
import 'validators/auth_validator.dart';
import '../core/errors/error_handler.dart';

/// Repository for authentication operations
/// Contains business logic and validation
/// No Firebase imports - all Firebase types handled in API layer
class AuthRepository {
  final AuthApi _authApi;

  AuthRepository(this._authApi);

  /// Get current user ID (for auth state)
  String? get currentUserId => _authApi.currentUser?.uid;

  /// Check if user is authenticated
  bool get isAuthenticated => _authApi.currentUser != null;

  /// Stream to listen to auth state changes (returns user ID)
  /// Maps Firebase User stream to String? stream (user ID)
  Stream<String?> get authStateChanges =>
      _authApi.authStateChanges.map((user) => user?.uid);

  /// Sign up with email and password
  /// Validates input, calls API, and maps result to UserModel
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      // Validate input using validator
      AuthValidator.validateSignUp(
        email: email,
        password: password,
        displayName: displayName,
      );

      // Call API and get DTO
      final userDto = await _authApi.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );

      // Map DTO to Model using mapper
      return UserMapper.fromDto(userDto);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirebaseAuthError(e));
    }
  }

  /// Sign in with email and password
  /// Validates input, calls API, and maps result to UserModel
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      // Validate input using validator
      AuthValidator.validateSignIn(email: email, password: password);

      // Call API and get DTO
      final userDto = await _authApi.signInWithEmail(
        email: email,
        password: password,
      );

      // Map DTO to Model using mapper
      return UserMapper.fromDto(userDto);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirebaseAuthError(e));
    }
  }

  /// Sign in with Google
  /// Calls API and maps result to UserModel
  Future<UserModel> signInWithGoogle() async {
    try {
      // Call API and get DTO
      final userDto = await _authApi.signInWithGoogle();

      // Map DTO to Model using mapper
      return UserMapper.fromDto(userDto);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirebaseAuthError(e));
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _authApi.signOut();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirebaseAuthError(e));
    }
  }

  /// Send password reset email
  /// Validates email and calls API
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      // Validate email
      final emailError = AuthValidator.validateEmail(email);
      if (emailError != null) {
        throw Exception(emailError);
      }

      await _authApi.sendPasswordResetEmail(email);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirebaseAuthError(e));
    }
  }

  /// Change password for current user
  /// Validates passwords and calls API
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      // Validate current password
      final currentPasswordError = AuthValidator.validatePassword(currentPassword);
      if (currentPasswordError != null) {
        throw Exception('Mật khẩu hiện tại: $currentPasswordError');
      }

      // Validate new password
      final newPasswordError = AuthValidator.validatePassword(newPassword);
      if (newPasswordError != null) {
        throw Exception('Mật khẩu mới: $newPasswordError');
      }

      // Check if passwords are different
      if (currentPassword == newPassword) {
        throw Exception('Mật khẩu mới phải khác mật khẩu hiện tại');
      }

      await _authApi.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } catch (e) {
      throw Exception(ErrorHandler.handleFirebaseAuthError(e));
    }
  }

  /// Get current user data
  /// Returns null if no user is logged in
  Future<UserModel?> getCurrentUserData() async {
    try {
      final currentUser = _authApi.currentUser;
      if (currentUser == null) {
        return null;
      }

      // Get user data DTO from API
      final userDto = await _authApi.getUserData(currentUser.uid);

      // Check if user data exists (uid will be empty if not found)
      if (userDto.uid.isEmpty) {
        return null;
      }

      // Map DTO to Model using mapper
      return UserMapper.fromDto(userDto);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Update user profile
  /// Validates input and calls API
  Future<void> updateProfile(UserModel user) async {
    try {
      // Validate display name
      final displayNameError = AuthValidator.validateDisplayName(
        user.displayName,
      );
      if (displayNameError != null) {
        throw Exception(displayNameError);
      }

      // Validate email
      final emailError = AuthValidator.validateEmail(user.email);
      if (emailError != null) {
        throw Exception(emailError);
      }

      await _authApi.updateUserData(user.uid, {
        'displayName': user.displayName,
        'email': user.email,
        'avatarUrl': user.avatarUrl,
      });
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }
}
