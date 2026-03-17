import 'package:flutter/foundation.dart';

/// Base provider class with common functionality
/// All providers should extend this class for consistent behavior
abstract class BaseProvider extends ChangeNotifier {
  bool _isDisposed = false;

  /// Check if provider has been disposed
  bool get isDisposed => _isDisposed;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  /// Safe notifyListeners that checks disposal state
  /// Prevents calling notifyListeners after disposal
  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Execute an async action with automatic error handling
  /// Returns the result or null if an error occurs
  ///
  /// Example:
  /// ```dart
  /// final user = await executeWithLoading(
  ///   () => repository.getUser(id),
  ///   onError: (error) => _errorMessage = error,
  /// );
  /// ```
  Future<T?> executeWithLoading<T>(
    Future<T> Function() action, {
    Function(String)? onError,
  }) async {
    try {
      return await action();
    } catch (e) {
      if (onError != null) {
        onError(e.toString());
      }
      return null;
    }
  }

  /// Execute an async action with loading state management
  /// Automatically sets loading to true before execution and false after
  ///
  /// Example:
  /// ```dart
  /// await executeWithLoadingState(
  ///   () => repository.signIn(email, password),
  ///   onStart: () => _isLoading = true,
  ///   onComplete: () => _isLoading = false,
  ///   onSuccess: (user) => _user = user,
  ///   onError: (error) => _errorMessage = error,
  /// );
  /// ```
  Future<T?> executeWithLoadingState<T>(
    Future<T> Function() action, {
    VoidCallback? onStart,
    VoidCallback? onComplete,
    Function(T)? onSuccess,
    Function(String)? onError,
  }) async {
    try {
      if (onStart != null) {
        onStart();
        notifyListeners();
      }

      final result = await action();

      if (onSuccess != null) {
        onSuccess(result);
      }

      return result;
    } catch (e) {
      if (onError != null) {
        onError(e.toString());
      }
      return null;
    } finally {
      if (onComplete != null) {
        onComplete();
        notifyListeners();
      }
    }
  }

  /// Clear all state and reset to initial values
  /// Should be implemented by child classes
  void clearState() {
    // Override in child classes to clear specific state
  }
}
