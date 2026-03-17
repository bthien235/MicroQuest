import '../../core/errors/error_messages.dart';

/// Validator for authentication-related inputs
/// Contains business validation rules for auth operations
class AuthValidator {
  /// Validate email format
  /// Returns error message if invalid, null if valid
  static String? validateEmail(String email) {
    if (email.isEmpty) {
      return ErrorMessages.emptyEmail;
    }

    // Email regex pattern
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return ErrorMessages.invalidEmail;
    }

    return null;
  }

  /// Validate password strength
  /// Returns error message if invalid, null if valid
  static String? validatePassword(String password) {
    if (password.isEmpty) {
      return ErrorMessages.emptyPassword;
    }

    if (password.length < 6) {
      return ErrorMessages.shortPassword;
    }

    return null;
  }

  /// Validate display name
  /// Returns error message if invalid, null if valid
  static String? validateDisplayName(String displayName) {
    if (displayName.isEmpty) {
      return ErrorMessages.emptyDisplayName;
    }

    if (displayName.length < 3) {
      return ErrorMessages.shortDisplayName;
    }

    return null;
  }

  /// Validate all sign up fields
  /// Throws exception if any field is invalid
  static void validateSignUp({
    required String email,
    required String password,
    required String displayName,
  }) {
    final emailError = validateEmail(email);
    if (emailError != null) throw Exception(emailError);

    final passwordError = validatePassword(password);
    if (passwordError != null) throw Exception(passwordError);

    final displayNameError = validateDisplayName(displayName);
    if (displayNameError != null) throw Exception(displayNameError);
  }

  /// Validate sign in fields
  /// Throws exception if any field is invalid
  static void validateSignIn({
    required String email,
    required String password,
  }) {
    final emailError = validateEmail(email);
    if (emailError != null) throw Exception(emailError);

    final passwordError = validatePassword(password);
    if (passwordError != null) throw Exception(passwordError);
  }
}
