import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../api/gemini_api.dart';
import '../api/lesson_api.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_messages.dart';
import '../core/helpers/document_parser.dart';
import '../core/helpers/lesson_matcher.dart';
import '../models/ai_suggestion_result_model.dart';
import '../models/lesson_model.dart';
import '../models/lesson_suggestion_result_model.dart';
import '../models/suggested_card_model.dart';
import '../models/suggested_lesson_model.dart';
import '../repositories/mappers/lesson_mapper.dart';
import '../repositories/validators/suggestion_validator.dart';

/// Repository for AI suggestion operations
/// Contains business logic for document parsing, AI generation, and lesson matching
/// Requirements: 2.1, 2.2, 3.1, 3.2, 3.3, 5.1, 5.2, 5.3
class AISuggestionRepository {
  final GeminiApi _geminiApi;
  final LessonApi _lessonApi;

  /// Minimum number of flashcards per new lesson (Requirement 3.4)
  static const int minFlashcardsPerLesson = 5;

  AISuggestionRepository({
    required GeminiApi geminiApi,
    required LessonApi lessonApi,
  })  : _geminiApi = geminiApi,
        _lessonApi = lessonApi;

  /// Parse document from File
  /// Returns extracted text content
  /// Requirements: 1.1, 1.2, 1.3, 1.4, 1.5
  Future<String> parseDocument(File file) async {
    final result = await DocumentParser.parseDocument(file);
    return result.content;
  }

  /// Parse document from bytes (for web/picker)
  /// Returns extracted text content
  Future<String> parseDocumentFromBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final result = await DocumentParser.parseDocumentFromBytes(
      bytes: bytes,
      fileName: fileName,
    );
    return result.content;
  }


  /// Generate AI suggestion from content
  /// Sends content to Gemini API and parses response
  /// Requirements: 2.1, 2.2, 3.1, 3.2, 3.3, 3.4, 3.5
  Future<AISuggestionResult> generateSuggestion({
    required String content,
    required String userId,
  }) async {
    // Validate content
    if (content.trim().isEmpty) {
      throw ValidationException(ErrorMessages.noContentToAnalyze);
    }

    // Get existing lessons for matching
    final existingLessons = await _getExistingLessons(userId);

    // Generate AI suggestion
    final prompt = _buildPrompt();
    final response = await _geminiApi.generateContent(
      prompt: prompt,
      content: content,
    );

    if (!response.success) {
      throw ApiException(response.errorMessage ?? ErrorMessages.aiConnectionError);
    }

    // Parse AI response
    final suggestion = _parseAIResponse(response.text);

    // Match existing lessons and update suggestion
    final updatedSuggestion = await _matchAndUpdateSuggestion(
      suggestion: suggestion,
      existingLessons: existingLessons,
    );

    // Validate the final suggestion
    final validationResult = validateSuggestion(updatedSuggestion);
    if (!validationResult.isValid) {
      throw ValidationException(
        validationResult.errors.isNotEmpty
            ? validationResult.errors.first
            : ErrorMessages.aiResponseInvalid,
      );
    }

    return updatedSuggestion;
  }

  /// Match existing lessons against topics
  /// Returns list of matching lessons with scores
  /// Requirements: 5.1, 5.2, 5.3
  Future<List<LessonMatchResult>> matchExistingLessons({
    required List<String> topics,
    required String userId,
  }) async {
    if (topics.isEmpty) {
      return [];
    }

    final existingLessons = await _getExistingLessons(userId);
    return LessonMatcher.findMatches(existingLessons, topics);
  }

  /// Generate AI suggestion for a single lesson/study set
  /// Returns flashcards suggestion based on content
  Future<LessonSuggestionResult> generateLessonSuggestion({
    required String content,
  }) async {
    // Validate content
    if (content.trim().isEmpty) {
      throw ValidationException(ErrorMessages.noContentToAnalyze);
    }

    // Generate AI suggestion
    final prompt = _buildLessonPrompt();
    final response = await _geminiApi.generateContent(
      prompt: prompt,
      content: content,
    );

    if (!response.success) {
      throw ApiException(response.errorMessage ?? ErrorMessages.aiConnectionError);
    }

    // Parse AI response
    final suggestion = _parseLessonAIResponse(response.text);

    // Validate the suggestion
    final validationResult = validateLessonSuggestion(suggestion);
    if (!validationResult.isValid) {
      throw ValidationException(
        validationResult.errors.isNotEmpty
            ? validationResult.errors.first
            : ErrorMessages.aiResponseInvalid,
      );
    }

    return suggestion;
  }

  /// Validate lesson suggestion result
  LessonSuggestionValidationResult validateLessonSuggestion(
    LessonSuggestionResult suggestion,
  ) {
    return SuggestionValidator.validateLessonSuggestion(suggestion);
  }

  /// Validate suggestion result
  /// Returns validation result with errors if any
  /// Requirements: 6.1, 6.2, 6.3, 6.4
  SuggestionValidationResult validateSuggestion(AISuggestionResult suggestion) {
    return SuggestionValidator.validateSuggestion(suggestion);
  }

  // ============ Private Methods ============

  /// Get existing lessons for the user (public + user's own)
  Future<List<LessonModel>> _getExistingLessons(String userId) async {
    try {
      // Get public lessons
      final publicLessonsDto = await _lessonApi.getPublicLessons();
      final publicLessons = publicLessonsDto.lessons
          .map((dto) => LessonMapper.fromDto(dto))
          .toList();

      // Get user's own lessons
      final userLessonsDto = await _lessonApi.getLessonsByCreator(userId);
      final userLessons = userLessonsDto.lessons
          .map((dto) => LessonMapper.fromDto(dto))
          .toList();

      // Combine and remove duplicates
      final allLessons = <String, LessonModel>{};
      for (final lesson in publicLessons) {
        allLessons[lesson.id] = lesson;
      }
      for (final lesson in userLessons) {
        allLessons[lesson.id] = lesson;
      }

      return allLessons.values.toList();
    } catch (e) {
      // Return empty list if fetching fails - AI can still generate new lessons
      return [];
    }
  }


  /// Build the prompt for Gemini API (Class suggestion)
  String _buildPrompt() {
    return '''
Bạn là một trợ lý AI giúp tạo nội dung học tập. Phân tích nội dung được cung cấp và tạo gợi ý cho một lớp học.

Yêu cầu:
1. Tạo tên lớp học phù hợp (5-20 ký tự)
2. Tạo mô tả ngắn gọn cho lớp học (10-50 ký tự)
3. Xác định các chủ đề/bài học từ nội dung
4. Với mỗi bài học, tạo:
   - Tiêu đề bài học (không trùng lặp) (5-20 ký tự)
   - Mô tả ngắn gọn(10-50 ký tự)
   - Ít nhất 5 flashcard - tối đa 50 flashcard (mỗi card có mặt trước là thuật ngữ/câu hỏi, mặt sau là định nghĩa/câu trả lời)

Trả về kết quả dưới dạng JSON với cấu trúc sau:
{
  "suggestedClassName": "Tên lớp học",
  "suggestedDescription": "Mô tả lớp học",
  "suggestedLessons": [
    {
      "title": "Tiêu đề bài học",
      "description": "Mô tả bài học",
      "cards": [
        {"front": "Thuật ngữ/Câu hỏi", "back": "Định nghĩa/Câu trả lời"},
        ...
      ]
    }
  ]
}

CHỈ trả về JSON, không có text khác.
''';
  }

  /// Build the prompt for Gemini API (Lesson/StudySet suggestion)
  String _buildLessonPrompt() {
    return '''
Bạn là một trợ lý AI giúp tạo bộ thẻ flashcard học tập. Phân tích nội dung được cung cấp và tạo gợi ý cho một bộ thẻ (study set).

Yêu cầu:
1. Tạo tiêu đề bộ thẻ phù hợp (5-20 ký tự)
2. Tạo mô tả ngắn gọn cho bộ thẻ (10-20 ký tự)
3. Tạo các flashcard từ nội dung:
   - Mỗi card có mặt trước (thuật ngữ/câu hỏi) và mặt sau (định nghĩa/câu trả lời)
   - Tạo ít nhất 5 flashcard
   - Tối đa 50 flashcard
   - Nội dung ngắn gọn, dễ nhớ

Trả về kết quả dưới dạng JSON với cấu trúc sau:
{
  "suggestedTitle": "Tiêu đề bộ thẻ",
  "suggestedDescription": "Mô tả bộ thẻ",
  "suggestedCards": [
    {"front": "Thuật ngữ/Câu hỏi", "back": "Định nghĩa/Câu trả lời"},
    {"front": "Thuật ngữ/Câu hỏi", "back": "Định nghĩa/Câu trả lời"}
  ]
}

CHỈ trả về JSON, không có text khác.
''';
  }

  /// Parse AI response text to AISuggestionResult
  /// Requirement: 2.2
  AISuggestionResult _parseAIResponse(String responseText) {
    try {
      // Extract JSON from response (handle markdown code blocks)
      String jsonStr = responseText.trim();
      
      // Remove markdown code block if present
      if (jsonStr.startsWith('```json')) {
        jsonStr = jsonStr.substring(7);
      } else if (jsonStr.startsWith('```')) {
        jsonStr = jsonStr.substring(3);
      }
      if (jsonStr.endsWith('```')) {
        jsonStr = jsonStr.substring(0, jsonStr.length - 3);
      }
      jsonStr = jsonStr.trim();

      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      
      // Parse basic fields
      final className = json['suggestedClassName'] as String? ?? '';
      final description = json['suggestedDescription'] as String? ?? '';
      
      // Parse lessons
      final lessonsJson = json['suggestedLessons'] as List<dynamic>? ?? [];
      final lessons = <SuggestedLesson>[];
      
      for (final lessonJson in lessonsJson) {
        final lessonMap = lessonJson as Map<String, dynamic>;
        final cardsJson = lessonMap['cards'] as List<dynamic>? ?? [];
        
        final cards = cardsJson.map((cardJson) {
          final cardMap = cardJson as Map<String, dynamic>;
          return SuggestedCard(
            front: cardMap['front'] as String? ?? '',
            back: cardMap['back'] as String? ?? '',
          );
        }).toList();

        // Ensure minimum flashcard count (Requirement 3.4)
        while (cards.length < minFlashcardsPerLesson) {
          cards.add(SuggestedCard(
            front: 'Thuật ngữ ${cards.length + 1}',
            back: 'Định nghĩa ${cards.length + 1}',
          ));
        }

        lessons.add(SuggestedLesson(
          existingLessonId: null,
          title: lessonMap['title'] as String? ?? '',
          description: lessonMap['description'] as String? ?? '',
          cards: cards,
          matchScore: 0.0,
          isExisting: false,
        ));
      }

      return AISuggestionResult(
        suggestedClassName: className,
        suggestedDescription: description,
        suggestedLessons: lessons,
      );
    } catch (e) {
      throw ParseException(ErrorMessages.aiResponseInvalid);
    }
  }


  /// Parse AI response for lesson suggestion
  LessonSuggestionResult _parseLessonAIResponse(String responseText) {
    try {
      // Extract JSON from response (handle markdown code blocks)
      String jsonStr = responseText.trim();

      // Remove markdown code block if present
      if (jsonStr.startsWith('```json')) {
        jsonStr = jsonStr.substring(7);
      } else if (jsonStr.startsWith('```')) {
        jsonStr = jsonStr.substring(3);
      }
      if (jsonStr.endsWith('```')) {
        jsonStr = jsonStr.substring(0, jsonStr.length - 3);
      }
      jsonStr = jsonStr.trim();

      final json = jsonDecode(jsonStr) as Map<String, dynamic>;

      // Parse basic fields
      final title = json['suggestedTitle'] as String? ?? '';
      final description = json['suggestedDescription'] as String? ?? '';

      // Parse cards
      final cardsJson = json['suggestedCards'] as List<dynamic>? ?? [];
      final cards = cardsJson.map((cardJson) {
        final cardMap = cardJson as Map<String, dynamic>;
        return SuggestedCard(
          front: cardMap['front'] as String? ?? '',
          back: cardMap['back'] as String? ?? '',
        );
      }).toList();

      // Ensure minimum flashcard count
      while (cards.length < minFlashcardsPerLesson) {
        cards.add(SuggestedCard(
          front: 'Thuật ngữ ${cards.length + 1}',
          back: 'Định nghĩa ${cards.length + 1}',
        ));
      }

      return LessonSuggestionResult(
        suggestedTitle: title,
        suggestedDescription: description,
        suggestedCards: cards,
      );
    } catch (e) {
      throw ParseException(ErrorMessages.aiResponseInvalid);
    }
  }

  /// Match AI-generated lessons with existing lessons and update suggestion
  /// Requirements: 3.2, 5.1, 5.2, 5.3
  Future<AISuggestionResult> _matchAndUpdateSuggestion({
    required AISuggestionResult suggestion,
    required List<LessonModel> existingLessons,
  }) async {
    if (existingLessons.isEmpty) {
      return suggestion;
    }

    final updatedLessons = <SuggestedLesson>[];
    final usedLessonIds = <String>{};

    for (final lesson in suggestion.suggestedLessons) {
      // Find best matching existing lesson
      final bestMatch = LessonMatcher.findBestMatch(existingLessons, lesson.title);

      if (bestMatch != null &&
          LessonMatcher.isExistingMatch(bestMatch.score) &&
          !usedLessonIds.contains(bestMatch.lesson.id)) {
        // Use existing lesson (Requirement 5.2, 5.3)
        usedLessonIds.add(bestMatch.lesson.id);
        updatedLessons.add(SuggestedLesson(
          existingLessonId: bestMatch.lesson.id,
          title: bestMatch.lesson.title,
          description: bestMatch.lesson.description,
          cards: [], // Existing lessons don't need cards
          matchScore: bestMatch.score,
          isExisting: true,
        ));
      } else {
        // Keep as new lesson (Requirement 3.3)
        updatedLessons.add(lesson);
      }
    }

    return suggestion.copyWith(suggestedLessons: updatedLessons);
  }
}
