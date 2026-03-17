import 'package:firebase_auth/firebase_auth.dart';
import 'error_messages.dart';

/// Centralized error handler for Firebase and application errors
/// Converts Firebase exceptions to user-friendly Vietnamese messages
class ErrorHandler {
  /// Handle Firebase Authentication errors
  /// Converts FirebaseAuthException to localized error messages
  static String handleFirebaseAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'weak-password':
          return ErrorMessages.weakPassword;
        case 'email-already-in-use':
          return ErrorMessages.emailInUse;
        case 'invalid-email':
          return ErrorMessages.invalidEmail;
        case 'user-not-found':
          return ErrorMessages.userNotFound;
        case 'wrong-password':
          return ErrorMessages.wrongPassword;
        case 'user-disabled':
          return ErrorMessages.userDisabled;
        case 'too-many-requests':
          return ErrorMessages.tooManyRequests;
        case 'operation-not-allowed':
          return ErrorMessages.operationNotAllowed;
        default:
          return '${ErrorMessages.authError}: ${error.message ?? ErrorMessages.unknownError}';
      }
    }
    return error.toString();
  }

  /// Handle Firebase Firestore errors
  /// Converts FirebaseException to localized error messages
  static String handleFirestoreError(dynamic error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return ErrorMessages.permissionDenied;
        case 'not-found':
          return ErrorMessages.dataNotFound;
        case 'unavailable':
          return ErrorMessages.serviceUnavailable;
        case 'deadline-exceeded':
          return ErrorMessages.timeout;
        case 'unauthenticated':
          return ErrorMessages.authError;
        default:
          return '${ErrorMessages.dataError}: ${error.message ?? ErrorMessages.unknownError}';
      }
    }
    return error.toString();
  }

  /// Handle generic errors
  /// Provides fallback error handling for unexpected errors
  static String handleGenericError(dynamic error) {
    if (error is FirebaseAuthException) {
      return handleFirebaseAuthError(error);
    }
    if (error is FirebaseException) {
      return handleFirestoreError(error);
    }
    if (error is Exception) {
      return error.toString();
    }
    return ErrorMessages.unknownError;
  }
}
