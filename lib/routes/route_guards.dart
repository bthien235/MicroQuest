import '../models/class_model.dart';
import '../models/lesson_model.dart';

/// Route guards for validating navigation arguments
/// Ensures data integrity before navigating to screens
class RouteGuards {
  // Private constructor to prevent instantiation
  RouteGuards._();

  /// Validate ClassModel before navigation
  /// Returns true if all required fields are present
  static bool validateClassModel(ClassModel? classModel) {
    if (classModel == null) return false;

    return classModel.id.isNotEmpty &&
        classModel.name.isNotEmpty &&
        classModel.teacherId.isNotEmpty &&
        classModel.teacherName.isNotEmpty;
  }

  /// Validate LessonModel before navigation
  /// Returns true if all required fields are present
  static bool validateLessonModel(LessonModel? lesson) {
    if (lesson == null) return false;

    return lesson.id.isNotEmpty && lesson.title.isNotEmpty;
  }

  /// Validate flashcard learning arguments
  /// Returns true if lesson and cards are valid
  static bool validateFlashcardArgs(Map<String, dynamic>? args) {
    if (args == null) return false;

    final lesson = args['lesson'];
    final cards = args['cards'];

    if (lesson is! LessonModel || cards is! List) {
      return false;
    }

    return validateLessonModel(lesson) && cards.isNotEmpty;
  }
}
