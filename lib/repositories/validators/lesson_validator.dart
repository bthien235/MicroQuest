import '../../core/errors/error_messages.dart';
import '../../core/errors/app_exception.dart';

/// Validator for lesson-related inputs
/// Contains business validation rules for lesson operations
class LessonValidator {
  /// Validate lesson title
  /// Returns error message if invalid, null if valid
  static String? validateTitle(String title) {
    if (title.isEmpty) {
      return ErrorMessages.emptyTitle;
    }

    if (title.length < 3) {
      return ErrorMessages.shortTitle;
    }

    return null;
  }

  /// Validate creator ID
  /// Returns error message if invalid, null if valid
  static String? validateCreatorId(String creatorId) {
    if (creatorId.isEmpty) {
      return ErrorMessages.emptyUserId;
    }

    return null;
  }

  /// Validate lesson ID
  /// Returns error message if invalid, null if valid
  static String? validateLessonId(String lessonId) {
    if (lessonId.isEmpty) {
      return ErrorMessages.emptyLessonId;
    }

    return null;
  }

  /// Validate create lesson fields
  /// Throws ValidationException if any field is invalid
  static void validateCreateLesson({
    required String title,
    required String creatorId,
  }) {
    final titleError = validateTitle(title);
    if (titleError != null) throw ValidationException(titleError);

    final creatorIdError = validateCreatorId(creatorId);
    if (creatorIdError != null) throw ValidationException(creatorIdError);
  }

  /// Validate update lesson fields
  /// Throws ValidationException if any field is invalid
  static void validateUpdateLesson({
    required String lessonId,
    required String title,
  }) {
    final lessonIdError = validateLessonId(lessonId);
    if (lessonIdError != null) throw ValidationException(lessonIdError);

    final titleError = validateTitle(title);
    if (titleError != null) throw ValidationException(titleError);
  }
}
