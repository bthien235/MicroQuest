/// Enum representing the loading state of a provider operation
enum LoadingState {
  /// Initial state, no operation has been performed
  idle,

  /// Operation is in progress
  loading,

  /// Operation completed successfully
  success,

  /// Operation failed with an error
  error,
}

/// Generic state wrapper for provider data
/// Provides consistent state management across all providers
class ProviderState<T> {
  /// Current loading state
  final LoadingState state;

  /// Data returned from the operation (if successful)
  final T? data;

  /// Error message (if operation failed)
  final String? errorMessage;

  ProviderState({this.state = LoadingState.idle, this.data, this.errorMessage});

  /// Check if operation is currently loading
  bool get isLoading => state == LoadingState.loading;

  /// Check if operation completed successfully
  bool get isSuccess => state == LoadingState.success;

  /// Check if operation failed
  bool get isError => state == LoadingState.error;

  /// Check if operation is in idle state
  bool get isIdle => state == LoadingState.idle;

  /// Check if data is available
  bool get hasData => data != null;

  /// Check if error message is available
  bool get hasError => errorMessage != null;

  /// Create a copy of this state with updated values
  ProviderState<T> copyWith({
    LoadingState? state,
    T? data,
    String? errorMessage,
  }) {
    return ProviderState<T>(
      state: state ?? this.state,
      data: data ?? this.data,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Create a loading state
  factory ProviderState.loading() {
    return ProviderState<T>(state: LoadingState.loading);
  }

  /// Create a success state with data
  factory ProviderState.success(T data) {
    return ProviderState<T>(state: LoadingState.success, data: data);
  }

  /// Create an error state with message
  factory ProviderState.error(String message) {
    return ProviderState<T>(state: LoadingState.error, errorMessage: message);
  }

  /// Create an idle state
  factory ProviderState.idle() {
    return ProviderState<T>(state: LoadingState.idle);
  }

  @override
  String toString() {
    return 'ProviderState(state: $state, hasData: $hasData, hasError: $hasError)';
  }
}
