/// Data Transfer Object for Gemini API response
class GeminiResponseDto {
  final String text;
  final bool success;
  final String? errorMessage;

  GeminiResponseDto({
    required this.text,
    required this.success,
    this.errorMessage,
  });

  /// Create a successful response
  factory GeminiResponseDto.success(String text) {
    return GeminiResponseDto(
      text: text,
      success: true,
      errorMessage: null,
    );
  }

  /// Create an error response
  factory GeminiResponseDto.error(String errorMessage) {
    return GeminiResponseDto(
      text: '',
      success: false,
      errorMessage: errorMessage,
    );
  }

  /// Create from JSON (for parsing API response)
  factory GeminiResponseDto.fromJson(Map<String, dynamic> json) {
    return GeminiResponseDto(
      text: json['text'] as String? ?? '',
      success: json['success'] as bool? ?? false,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'success': success,
      'errorMessage': errorMessage,
    };
  }

  @override
  String toString() {
    return 'GeminiResponseDto(success: $success, textLength: ${text.length})';
  }
}
