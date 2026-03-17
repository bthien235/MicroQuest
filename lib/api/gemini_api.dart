import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'dtos/gemini_response_dto.dart';

/// API wrapper for Google Gemini AI
/// Handles all communication with Gemini API with Model Fallback Mechanism
class GeminiApi {
  /// Model priority list - sorted by preference
  /// 1st: gemini-2.5-flash (Best balance)
  /// 2nd: gemini-2.5-flash-lite (Backup - lighter, more available)
  static const List<String> _modelPriorityList = [
    'gemini-2.5-flash',
    'gemini-2.5-flash-lite',
  ];

  static const Duration _timeout = Duration(seconds: 30);

  final String _apiKey;

  /// Cache for GenerativeModel instances by model name
  final Map<String, GenerativeModel> _modelCache = {};

  GeminiApi({required String apiKey}) : _apiKey = apiKey;

  /// Shared generation config for all models
  GenerationConfig get _generationConfig => GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 8192,
      );

  /// Safety settings for all models
  List<SafetySetting> get _safetySettings => [
        SafetySetting(
          HarmCategory.harassment,
          HarmBlockThreshold.medium,
        ),
        SafetySetting(
          HarmCategory.hateSpeech,
          HarmBlockThreshold.medium,
        ),
        SafetySetting(
          HarmCategory.sexuallyExplicit,
          HarmBlockThreshold.medium,
        ),
        SafetySetting(
          HarmCategory.dangerousContent,
          HarmBlockThreshold.medium,
        ),
      ];

  /// Get or create a GenerativeModel for the specified model name
  GenerativeModel _getModel(String modelName) {
    if (!_modelCache.containsKey(modelName)) {
      _modelCache[modelName] = GenerativeModel(
        model: modelName,
        apiKey: _apiKey,
        generationConfig: _generationConfig,
        safetySettings: _safetySettings,
      );
    }
    return _modelCache[modelName]!;
  }

  /// Generate content using Gemini API with Model Fallback Mechanism
  ///
  /// [prompt] - The instruction/system prompt for the AI
  /// [content] - The user content to analyze
  ///
  /// Returns [GeminiResponseDto] with success/error status
  Future<GeminiResponseDto> generateContent({
    required String prompt,
    required String content,
  }) async {
    // Validate inputs
    if (prompt.trim().isEmpty) {
      return GeminiResponseDto.error('Prompt không được để trống');
    }
    if (content.trim().isEmpty) {
      return GeminiResponseDto.error('Nội dung không được để trống');
    }

    // Combine prompt and content
    final fullPrompt = '''
$prompt

Nội dung cần phân tích:
$content
''';

    Object? lastException;

    // Try each model in priority order
    for (int i = 0; i < _modelPriorityList.length; i++) {
      final modelName = _modelPriorityList[i];
      final isLastModel = i == _modelPriorityList.length - 1;

      debugPrint('[GeminiApi] [INFO] Attempting with $modelName...');

      try {
        final model = _getModel(modelName);
        final response = await model
            .generateContent([Content.text(fullPrompt)]).timeout(
          _timeout,
          onTimeout: () => throw TimeoutException(
            'Yêu cầu đã hết thời gian chờ',
          ),
        );

        // Extract text from response
        final responseText = response.text;
        if (responseText == null || responseText.isEmpty) {
          return GeminiResponseDto.error(
            'AI không trả về kết quả. Vui lòng thử lại.',
          );
        }

        debugPrint('[GeminiApi] [SUCCESS] Response received from $modelName');
        return GeminiResponseDto.success(responseText);
      } on TimeoutException catch (e) {
        debugPrint('[GeminiApi] [TIMEOUT] $modelName: ${e.message}');
        lastException = e;

        if (isLastModel) {
          return GeminiResponseDto.error(
            e.message ?? 'Yêu cầu đã hết thời gian chờ. Vui lòng thử lại.',
          );
        }

        // Continue to next model
        debugPrint(
            '[GeminiApi] [SWITCH] $modelName -> ${_modelPriorityList[i + 1]}');
      } on ServerException catch (e) {
        // ServerException must be caught before GenerativeAIException (subtype)
        debugPrint('[GeminiApi] [SERVER_ERROR] $modelName: ${e.message}');
        lastException = e;

        if (isLastModel) {
          return GeminiResponseDto.error(
            'Server đang quá tải. Vui lòng thử lại sau.',
          );
        }

        // Continue to next model
        debugPrint(
            '[GeminiApi] [SWITCH] $modelName -> ${_modelPriorityList[i + 1]}');
      } on GenerativeAIException catch (e) {
        debugPrint('[GeminiApi] [API_ERROR] $modelName: ${e.message}');
        lastException = e;

        // Check if error is retryable (quota/overload related)
        if (_isRetryableError(e)) {
          if (isLastModel) {
            return _handleGenerativeAIException(e);
          }

          // Continue to next model
          debugPrint(
              '[GeminiApi] [SWITCH] $modelName -> ${_modelPriorityList[i + 1]}');
          continue;
        }

        // Non-retryable error, return immediately
        return _handleGenerativeAIException(e);
      } catch (e) {
        debugPrint('[GeminiApi] [ERROR] Unexpected error with $modelName: $e');
        lastException = e;

        if (isLastModel) {
          return GeminiResponseDto.error(
            'Không thể kết nối đến AI. Vui lòng thử lại sau.',
          );
        }

        // Continue to next model for generic errors
        debugPrint(
            '[GeminiApi] [SWITCH] $modelName -> ${_modelPriorityList[i + 1]}');
      }
    }

    // Fallback - should not reach here normally
    debugPrint('[GeminiApi] [FATAL] All models failed: $lastException');
    return GeminiResponseDto.error(
      'Tất cả các model AI đều không khả dụng. Vui lòng thử lại sau.',
    );
  }

  /// Check if the error is retryable (quota/overload related)
  bool _isRetryableError(GenerativeAIException e) {
    final message = e.message.toLowerCase();
    return message.contains('quota') ||
        message.contains('rate limit') ||
        message.contains('resource exhausted') ||
        message.contains('resourceexhausted') ||
        message.contains('overloaded') ||
        message.contains('server overloaded') ||
        message.contains('503') ||
        message.contains('429') ||
        message.contains('unavailable') ||
        message.contains('capacity');
  }

  /// Handle specific Gemini API exceptions
  GeminiResponseDto _handleGenerativeAIException(GenerativeAIException e) {
    final message = e.message.toLowerCase();

    if (message.contains('api key') || message.contains('invalid')) {
      return GeminiResponseDto.error(
        'API key không hợp lệ. Vui lòng kiểm tra cấu hình.',
      );
    }

    if (message.contains('quota') ||
        message.contains('rate limit') ||
        message.contains('resource exhausted')) {
      return GeminiResponseDto.error(
        'Đã vượt quá giới hạn yêu cầu. Vui lòng thử lại sau.',
      );
    }

    if (message.contains('blocked') || message.contains('safety')) {
      return GeminiResponseDto.error(
        'Nội dung không phù hợp với chính sách an toàn.',
      );
    }

    if (message.contains('overloaded') || message.contains('unavailable')) {
      return GeminiResponseDto.error(
        'Server AI đang quá tải. Vui lòng thử lại sau.',
      );
    }

    return GeminiResponseDto.error(
      'Lỗi từ AI: ${e.message}',
    );
  }
}

/// Custom timeout exception
class TimeoutException implements Exception {
  final String? message;
  TimeoutException(this.message);
}
