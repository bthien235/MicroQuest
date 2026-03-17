import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../models/ai_suggestion_result_model.dart';
import '../models/lesson_suggestion_result_model.dart';
import '../models/suggested_card_model.dart';
import '../models/suggested_lesson_model.dart';
import '../repositories/ai_suggestion_repository.dart';
import 'base/base_provider.dart';
import 'base/provider_state.dart';

/// Provider for AI suggestion state management
/// Handles document upload, AI suggestion generation, and editing
/// Requirements: 1.1, 2.1, 2.3, 4.2
class AISuggestionProvider extends BaseProvider {
  final AISuggestionRepository _repository;

  /// State for AI suggestion result (for class)
  ProviderState<AISuggestionResult> _suggestionState = ProviderState.idle();

  /// State for lesson suggestion result (for study set)
  ProviderState<LessonSuggestionResult> _lessonSuggestionState = ProviderState.idle();

  /// Uploaded file information
  PlatformFile? _uploadedFile;

  /// Extracted content from document
  String? _extractedContent;

  /// Progress message during processing
  String? _progressMessage;

  // Getters
  ProviderState<AISuggestionResult> get suggestionState => _suggestionState;
  ProviderState<LessonSuggestionResult> get lessonSuggestionState => _lessonSuggestionState;
  PlatformFile? get uploadedFile => _uploadedFile;
  String? get extractedContent => _extractedContent;
  String? get progressMessage => _progressMessage;

  /// Check if a file has been uploaded
  bool get hasUploadedFile => _uploadedFile != null;

  /// Check if content has been extracted
  bool get hasExtractedContent =>
      _extractedContent != null && _extractedContent!.isNotEmpty;

  /// Check if suggestion is available (for class)
  bool get hasSuggestion => _suggestionState.hasData;

  /// Check if lesson suggestion is available (for study set)
  bool get hasLessonSuggestion => _lessonSuggestionState.hasData;

  /// Get current suggestion result (for class)
  AISuggestionResult? get suggestion => _suggestionState.data;

  /// Get current lesson suggestion result (for study set)
  LessonSuggestionResult? get lessonSuggestion => _lessonSuggestionState.data;

  // Constructor
  AISuggestionProvider(this._repository);

  /// Pick and parse document file
  /// Opens file picker and extracts content from selected file
  /// Requirements: 1.1, 1.2, 1.3, 1.4, 1.5
  Future<bool> pickAndParseDocument() async {
    try {
      // Open file picker
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['docx', 'xlsx', 'txt', 'pdf'],
        withData: true, // Required for web support
      );

      if (result == null || result.files.isEmpty) {
        return false;
      }

      final file = result.files.first;
      _uploadedFile = file;
      _progressMessage = 'Đang đọc tài liệu...';
      notifyListeners();

      // Parse document content
      String content;
      if (file.bytes != null) {
        // Web/memory-based file
        content = await _repository.parseDocumentFromBytes(
          bytes: file.bytes!,
          fileName: file.name,
        );
      } else if (file.path != null) {
        // Native file with path
        content = await _repository.parseDocument(File(file.path!));
      } else {
        throw Exception('Không thể đọc file');
      }

      _extractedContent = content;
      _progressMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _progressMessage = null;
      _suggestionState = ProviderState.error(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Generate AI suggestion from content
  /// Sends content to AI and receives suggestion
  /// Requirements: 2.1, 2.3
  Future<bool> generateSuggestion({
    required String userId,
    String? additionalContent,
  }) async {
    // Determine content to analyze
    final content = additionalContent ?? _extractedContent;

    if (content == null || content.trim().isEmpty) {
      _suggestionState = ProviderState.error(
        'Vui lòng tải tài liệu hoặc nhập thông tin lớp học trước.',
      );
      notifyListeners();
      return false;
    }

    // Set loading state with progress message (Requirement 2.3)
    _suggestionState = ProviderState.loading();
    _progressMessage = 'Đang phân tích nội dung...';
    notifyListeners();

    try {
      _progressMessage = 'Đang tạo gợi ý từ AI...';
      notifyListeners();

      final result = await _repository.generateSuggestion(
        content: content,
        userId: userId,
      );

      _suggestionState = ProviderState.success(result);
      _progressMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _suggestionState = ProviderState.error(e.toString());
      _progressMessage = null;
      notifyListeners();
      return false;
    }
  }

  /// Update suggestion result for editing
  /// Allows user to modify suggestion before applying
  /// Requirement: 4.2
  void updateSuggestion(AISuggestionResult updated) {
    if (_suggestionState.hasData) {
      _suggestionState = ProviderState.success(updated);
      notifyListeners();
    }
  }

  /// Update class name in suggestion
  void updateClassName(String newName) {
    if (_suggestionState.hasData) {
      final updated = _suggestionState.data!.copyWith(
        suggestedClassName: newName,
      );
      _suggestionState = ProviderState.success(updated);
      notifyListeners();
    }
  }

  /// Update description in suggestion
  void updateDescription(String newDescription) {
    if (_suggestionState.hasData) {
      final updated = _suggestionState.data!.copyWith(
        suggestedDescription: newDescription,
      );
      _suggestionState = ProviderState.success(updated);
      notifyListeners();
    }
  }

  /// Remove a lesson from suggestion
  /// Requirement: 4.3
  void removeLesson(int index) {
    if (_suggestionState.hasData) {
      final lessons = List<SuggestedLesson>.from(
        _suggestionState.data!.suggestedLessons,
      );
      if (index >= 0 && index < lessons.length) {
        lessons.removeAt(index);
        final updated = _suggestionState.data!.copyWith(
          suggestedLessons: lessons,
        );
        _suggestionState = ProviderState.success(updated);
        notifyListeners();
      }
    }
  }

  /// Update a specific lesson in suggestion
  void updateLesson(int index, SuggestedLesson updatedLesson) {
    if (_suggestionState.hasData) {
      final lessons = List<SuggestedLesson>.from(
        _suggestionState.data!.suggestedLessons,
      );
      if (index >= 0 && index < lessons.length) {
        lessons[index] = updatedLesson;
        final updated = _suggestionState.data!.copyWith(
          suggestedLessons: lessons,
        );
        _suggestionState = ProviderState.success(updated);
        notifyListeners();
      }
    }
  }

  /// Clear suggestion and reset state
  void clearSuggestion() {
    _suggestionState = ProviderState.idle();
    _uploadedFile = null;
    _extractedContent = null;
    _progressMessage = null;
    notifyListeners();
  }

  /// Clear only the uploaded file (keep suggestion if any)
  void clearUploadedFile() {
    _uploadedFile = null;
    _extractedContent = null;
    notifyListeners();
  }

  /// Clear error state
  void clearError() {
    if (_suggestionState.isError) {
      _suggestionState = ProviderState.idle();
      notifyListeners();
    }
    if (_lessonSuggestionState.isError) {
      _lessonSuggestionState = ProviderState.idle();
      notifyListeners();
    }
  }

  // ============ Lesson Suggestion Methods ============

  /// Generate AI suggestion for a single lesson/study set
  Future<bool> generateLessonSuggestion({
    String? additionalContent,
  }) async {
    // Determine content to analyze
    final content = additionalContent ?? _extractedContent;

    if (content == null || content.trim().isEmpty) {
      _lessonSuggestionState = ProviderState.error(
        'Vui lòng tải tài liệu hoặc nhập thông tin bộ thẻ trước.',
      );
      notifyListeners();
      return false;
    }

    // Set loading state with progress message
    _lessonSuggestionState = ProviderState.loading();
    _progressMessage = 'Đang phân tích nội dung...';
    notifyListeners();

    try {
      _progressMessage = 'Đang tạo gợi ý flashcard từ AI...';
      notifyListeners();

      final result = await _repository.generateLessonSuggestion(
        content: content,
      );

      _lessonSuggestionState = ProviderState.success(result);
      _progressMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _lessonSuggestionState = ProviderState.error(e.toString());
      _progressMessage = null;
      notifyListeners();
      return false;
    }
  }

  /// Update lesson suggestion result for editing
  void updateLessonSuggestion(LessonSuggestionResult updated) {
    if (_lessonSuggestionState.hasData) {
      _lessonSuggestionState = ProviderState.success(updated);
      notifyListeners();
    }
  }

  /// Update title in lesson suggestion
  void updateLessonTitle(String newTitle) {
    if (_lessonSuggestionState.hasData) {
      final updated = _lessonSuggestionState.data!.copyWith(
        suggestedTitle: newTitle,
      );
      _lessonSuggestionState = ProviderState.success(updated);
      notifyListeners();
    }
  }

  /// Update description in lesson suggestion
  void updateLessonDescription(String newDescription) {
    if (_lessonSuggestionState.hasData) {
      final updated = _lessonSuggestionState.data!.copyWith(
        suggestedDescription: newDescription,
      );
      _lessonSuggestionState = ProviderState.success(updated);
      notifyListeners();
    }
  }

  /// Remove a card from lesson suggestion
  void removeCard(int index) {
    if (_lessonSuggestionState.hasData) {
      final cards = List<SuggestedCard>.from(
        _lessonSuggestionState.data!.suggestedCards,
      );
      if (index >= 0 && index < cards.length) {
        cards.removeAt(index);
        final updated = _lessonSuggestionState.data!.copyWith(
          suggestedCards: cards,
        );
        _lessonSuggestionState = ProviderState.success(updated);
        notifyListeners();
      }
    }
  }

  /// Update a specific card in lesson suggestion
  void updateCard(int index, SuggestedCard updatedCard) {
    if (_lessonSuggestionState.hasData) {
      final cards = List<SuggestedCard>.from(
        _lessonSuggestionState.data!.suggestedCards,
      );
      if (index >= 0 && index < cards.length) {
        cards[index] = updatedCard;
        final updated = _lessonSuggestionState.data!.copyWith(
          suggestedCards: cards,
        );
        _lessonSuggestionState = ProviderState.success(updated);
        notifyListeners();
      }
    }
  }

  /// Clear lesson suggestion and reset state
  void clearLessonSuggestion() {
    _lessonSuggestionState = ProviderState.idle();
    _uploadedFile = null;
    _extractedContent = null;
    _progressMessage = null;
    notifyListeners();
  }

  @override
  void clearState() {
    clearSuggestion();
    clearLessonSuggestion();
  }
}
