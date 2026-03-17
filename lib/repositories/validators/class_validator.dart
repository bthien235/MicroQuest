import '../../core/errors/error_messages.dart';

/// Validator for class-related inputs
/// Contains business validation rules for class operations
class ClassValidator {
  /// Validate class name
  /// Returns error message if invalid, null if valid
  static String? validateClassName(String name) {
    if (name.isEmpty) {
      return ErrorMessages.emptyClassName;
    }

    if (name.length < 3) {
      return ErrorMessages.shortClassName;
    }

    return null;
  }

  /// Validate class description
  /// Returns error message if invalid, null if valid
  static String? validateDescription(String description) {
    if (description.isEmpty) {
      return ErrorMessages.emptyDescription;
    }

    return null;
  }

  /// Validate teacher ID
  /// Returns error message if invalid, null if valid
  static String? validateTeacherId(String teacherId) {
    if (teacherId.isEmpty) {
      return ErrorMessages.emptyUserId;
    }

    return null;
  }

  /// Validate class ID
  /// Returns error message if invalid, null if valid
  static String? validateClassId(String classId) {
    if (classId.isEmpty) {
      return ErrorMessages.emptyClassId;
    }

    return null;
  }

  /// Validate member ID
  /// Returns error message if invalid, null if valid
  static String? validateMemberId(String memberId) {
    if (memberId.isEmpty) {
      return ErrorMessages.emptyMemberId;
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

  /// Validate create class fields
  /// Throws exception if any field is invalid
  static void validateCreateClass({
    required String name,
    required String description,
    required String teacherId,
    required String teacherName,
  }) {
    final nameError = validateClassName(name);
    if (nameError != null) throw Exception(nameError);

    final descError = validateDescription(description);
    if (descError != null) throw Exception(descError);

    final teacherIdError = validateTeacherId(teacherId);
    if (teacherIdError != null) throw Exception(teacherIdError);

    if (teacherName.isEmpty) {
      throw Exception(ErrorMessages.emptyDisplayName);
    }
  }

  /// Validate update class fields
  /// Throws exception if any field is invalid
  static void validateUpdateClass({
    required String classId,
    required String name,
    required String description,
  }) {
    final classIdError = validateClassId(classId);
    if (classIdError != null) throw Exception(classIdError);

    final nameError = validateClassName(name);
    if (nameError != null) throw Exception(nameError);

    final descError = validateDescription(description);
    if (descError != null) throw Exception(descError);
  }
}
