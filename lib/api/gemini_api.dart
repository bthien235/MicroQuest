import 'package:google_generative_ai/google_generative_ai.dart';
import 'dtos/gemini_response_dto.dart';

/// API wrapper for Google Gemini AI
/// Handles all communication with Gemini API
class GeminiApi {
  // Use gemini-2.0-flash-lite for better availability
  // Other options: 'gemini-pro', 'gemini-1.5-flash-latest', 'gemini-2.0-flash'
  static const String _defaultModel = 'gemini-2.0-flash-lite';
  static const Duration _timeout = Duration(seconds: 30);

  final String _apiKey;
  GenerativeModel? _model;

  GeminiApi({required String apiKey}) : _apiKey = apiKey;

  /// Initialize the Gemini model lazily
  GenerativeModel get _generativeModel {
    _model ??= GenerativeModel(
      model: _defaultModel,
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 8192,
      ),
    );
    return _model!;
  }

  /// Generate content using Gemini API
  /// 
  /// [prompt] - The instruction/system prompt for the AI
  /// [content] - The user content to analyze
  /// 
  /// Returns [GeminiResponseDto] with success/error status
  Future<GeminiResponseDto> generateContent({
    required String prompt,
    required String content,
  }) async {
    try {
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

      // Generate content with timeout
      final response = await _generativeModel
          .generateContent([Content.text(fullPrompt)])
          .timeout(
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

      return GeminiResponseDto.success(responseText);
    } on TimeoutException catch (e) {
      return GeminiResponseDto.error(
        e.message ?? 'Yêu cầu đã hết thời gian chờ. Vui lòng thử lại.',
      );
    } on GenerativeAIException catch (e) {
      return _handleGenerativeAIException(e);
    } catch (e) {
      return GeminiResponseDto.error(
        'Không thể kết nối đến AI. Vui lòng thử lại sau.',
      );
    }
  }

  /// Handle specific Gemini API exceptions
  GeminiResponseDto _handleGenerativeAIException(GenerativeAIException e) {
    final message = e.message.toLowerCase();

    if (message.contains('api key') || message.contains('invalid')) {
      return GeminiResponseDto.error(
        'API key không hợp lệ. Vui lòng kiểm tra cấu hình.',
      );
    }

    if (message.contains('quota') || message.contains('rate limit')) {
      return GeminiResponseDto.error(
        'Đã vượt quá giới hạn yêu cầu. Vui lòng thử lại sau.',
      );
    }

    if (message.contains('blocked') || message.contains('safety')) {
      return GeminiResponseDto.error(
        'Nội dung không phù hợp với chính sách an toàn.',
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
