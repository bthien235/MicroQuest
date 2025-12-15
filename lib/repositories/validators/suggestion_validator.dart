import '../../core/errors/error_messages.dart';
import '../../models/ai_suggestion_result_model.dart';
import '../../models/lesson_suggestion_result_model.dart';
import '../../models/suggested_lesson_model.dart';
import '../../models/suggested_card_model.dart';

/// Validation result containing all errors found
class SuggestionValidationResult {
  final bool isValid;
  final List<String> errors;

  SuggestionValidationResult({
    required this.isValid,
    required this.errors,
  });

  factory SuggestionValidationResult.valid() {
    return SuggestionValidationResult(isValid: true, errors: []);
  }

  factory SuggestionValidationResult.invalid(List<String> errors) {
    return SuggestionValidationResult(isValid: false, errors: errors);
  }
}

/// Validator for AI suggestion-related inputs
/// Contains business validation rules for suggestion operations
/// Requirements: 6.1, 6.2, 6.3, 6.4
class SuggestionValidator {
  // Validation constants
  static const int minClassNameLength = 5;
  static const int maxClassNameLength = 100;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 500;
  static const int minFlashcardContentLength = 2;

  /// Validate class name length (5-100 characters)
  /// Returns error message if invalid, null if valid
  /// Requirement: 6.1
  static String? validateClassName(String name) {
    if (name.isEmpty) {
      return ErrorMessages.suggestionEmptyClassName;
    }

    if (name.length < minClassNameLength) {
      return ErrorMessages.suggestionClassNameTooShort;
    }

    if (name.length > maxClassNameLength) {
      return ErrorMessages.suggestionClassNameTooLong;
    }

    return null;
  }

  /// Validate description length (10-500 characters)
  /// Returns error message if invalid, null if valid
  /// Requirement: 6.2
  static String? validateDescription(String description) {
    if (description.isEmpty) {
      return ErrorMessages.suggestionEmptyDescription;
    }

    if (description.length < minDescriptionLength) {
      return ErrorMessages.suggestionDescriptionTooShort;
    }

    if (description.length > maxDescriptionLength) {
      return ErrorMessages.suggestionDescriptionTooLong;
    }

    return null;
  }

  /// Validate flashcard front content (min 2 characters)
  /// Returns error message if invalid, null if valid
  /// Requirement: 6.3
  static String? validateFlashcardFront(String front) {
    if (front.length < minFlashcardContentLength) {
      return ErrorMessages.suggestionFlashcardFrontTooShort;
    }

    return null;
  }

  /// Validate flashcard back content (min 2 characters)
  /// Returns error message if invalid, null if valid
  /// Requirement: 6.3
  static String? validateFlashcardBack(String back) {
    if (back.length < minFlashcardContentLength) {
      return ErrorMessages.suggestionFlashcardBackTooShort;
    }

    return null;
  }

  /// Validate a single flashcard
  /// Returns list of error messages, empty if valid
  /// Requirement: 6.3
  static List<String> validateFlashcard(SuggestedCard card) {
    final errors = <String>[];

    final frontError = validateFlashcardFront(card.front);
    if (frontError != null) errors.add(frontError);

    final backError = validateFlashcardBack(card.back);
    if (backError != null) errors.add(backError);

    return errors;
  }

  /// Validate lesson title
  /// Returns error message if invalid, null if valid
  static String? validateLessonTitle(String title) {
    if (title.isEmpty) {
      return ErrorMessages.suggestionEmptyLessonTitle;
    }

    return null;
  }

  /// Validate title uniqueness within a list of lessons
  /// Returns error message if duplicates found, null if all unique
  /// Requirement: 6.4
  static String? validateTitleUniqueness(List<SuggestedLesson> lessons) {
    final titles = <String>{};

    for (final lesson in lessons) {
      final normalizedTitle = lesson.title.toLowerCase().trim();
      if (titles.contains(normalizedTitle)) {
        return ErrorMessages.suggestionDuplicateLessonTitle;
      }
      titles.add(normalizedTitle);
    }

    return null;
  }

  /// Validate a single suggested lesson
  /// Returns list of error messages, empty if valid
  static List<String> validateLesson(SuggestedLesson lesson) {
    final errors = <String>[];

    final titleError = validateLessonTitle(lesson.title);
    if (titleError != null) errors.add(titleError);

    // Validate all flashcards in the lesson
    for (final card in lesson.cards) {
      errors.addAll(validateFlashcard(card));
    }

    return errors;
  }

  /// Validate complete AI suggestion result
  /// Returns SuggestionValidationResult with all errors found
  /// Requirements: 6.1, 6.2, 6.3, 6.4
  static SuggestionValidationResult validateSuggestion(
    AISuggestionResult suggestion,
  ) {
    final errors = <String>[];

    // Validate class name (Requirement 6.1)
    final classNameError = validateClassName(suggestion.suggestedClassName);
    if (classNameError != null) errors.add(classNameError);

    // Validate description (Requirement 6.2)
    final descriptionError =
        validateDescription(suggestion.suggestedDescription);
    if (descriptionError != null) errors.add(descriptionError);

    // Validate title uniqueness (Requirement 6.4)
    final uniquenessError =
        validateTitleUniqueness(suggestion.suggestedLessons);
    if (uniquenessError != null) errors.add(uniquenessError);

    // Validate each lesson and its flashcards (Requirement 6.3)
    for (final lesson in suggestion.suggestedLessons) {
      errors.addAll(validateLesson(lesson));
    }

    if (errors.isEmpty) {
      return SuggestionValidationResult.valid();
    }

    return SuggestionValidationResult.invalid(errors);
  }

  /// Check if class name is valid
  static bool isValidClassName(String name) {
    return validateClassName(name) == null;
  }

  /// Check if description is valid
  static bool isValidDescription(String description) {
    return validateDescription(description) == null;
  }

  /// Check if flashcard content is valid
  static bool isValidFlashcardContent(String content) {
    return content.length >= minFlashcardContentLength;
  }

  /// Check if all lesson titles are unique
  static bool hasUniqueTitles(List<SuggestedLesson> lessons) {
    return validateTitleUniqueness(lessons) == null;
  }

  /// Validate lesson title for study set (5-100 characters)
  static String? validateStudySetTitle(String title) {
    if (title.isEmpty) {
      return ErrorMessages.suggestionEmptyLessonTitle;
    }

    if (title.length < minClassNameLength) {
      return 'Tiêu đề bộ thẻ phải có ít nhất $minClassNameLength ký tự';
    }

    if (title.length > maxClassNameLength) {
      return 'Tiêu đề bộ thẻ không được quá $maxClassNameLength ký tự';
    }

    return null;
  }

  /// Validate complete lesson suggestion result
  static LessonSuggestionValidationResult validateLessonSuggestion(
    LessonSuggestionResult suggestion,
  ) {
    final errors = <String>[];

    // Validate title
    final titleError = validateStudySetTitle(suggestion.suggestedTitle);
    if (titleError != null) errors.add(titleError);

    // Validate description (optional but if provided, check length)
    if (suggestion.suggestedDescription.isNotEmpty) {
      if (suggestion.suggestedDescription.length > maxDescriptionLength) {
        errors.add(ErrorMessages.suggestionDescriptionTooLong);
      }
    }

    // Validate cards
    if (suggestion.suggestedCards.isEmpty) {
      errors.add('Bộ thẻ phải có ít nhất 1 flashcard');
    } else {
      for (int i = 0; i < suggestion.suggestedCards.length; i++) {
        final card = suggestion.suggestedCards[i];
        final cardErrors = validateFlashcard(card);
        for (final error in cardErrors) {
          errors.add('Thẻ ${i + 1}: $error');
        }
      }
    }

    if (errors.isEmpty) {
      return LessonSuggestionValidationResult.valid();
    }

    return LessonSuggestionValidationResult.invalid(errors);
  }
}

/// Validation result for lesson suggestion
class LessonSuggestionValidationResult {
  final bool isValid;
  final List<String> errors;

  LessonSuggestionValidationResult({
    required this.isValid,
    required this.errors,
  });

  factory LessonSuggestionValidationResult.valid() {
    return LessonSuggestionValidationResult(isValid: true, errors: []);
  }

  factory LessonSuggestionValidationResult.invalid(List<String> errors) {
    return LessonSuggestionValidationResult(isValid: false, errors: errors);
  }
}
