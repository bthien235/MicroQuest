/// Base exception class for all application exceptions
/// Provides consistent error handling across the app
abstract class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, {this.code});

  @override
  String toString() => message;
}

/// Exception for authentication-related errors
/// Used when Firebase Auth operations fail
class AuthException extends AppException {
  AuthException(super.message, {super.code});
}

/// Exception for validation errors
/// Used when user input or business rules are violated
class ValidationException extends AppException {
  ValidationException(super.message);
}

/// Exception for network-related errors
/// Used when network operations fail
class NetworkException extends AppException {
  NetworkException(super.message);
}

/// Exception for data-related errors
/// Used when Firestore or data operations fail
class DataException extends AppException {
  DataException(super.message);
}
