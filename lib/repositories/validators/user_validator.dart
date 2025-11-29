import '../../core/errors/error_messages.dart';

/// Validator for user-related inputs
/// Contains business validation rules for user operations
class UserValidator {
  /// Validate user ID
  /// Returns error message if invalid, null if valid
  static String? validateUserId(String uid) {
    if (uid.isEmpty) {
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

  /// Validate achievement ID
  /// Returns error message if invalid, null if valid
  static String? validateAchievementId(String achievementId) {
    if (achievementId.isEmpty) {
      return ErrorMessages.emptyAchievementId;
    }

    return null;
  }

  /// Validate XP value
  /// Returns error message if invalid, null if valid
  static String? validateXP(int xp) {
    if (xp < 0) {
      return ErrorMessages.negativeXP;
    }

    return null;
  }

  /// Validate card counts
  /// Returns error message if invalid, null if valid
  static String? validateCardCounts({
    required int completedCards,
    required int totalCards,
  }) {
    if (completedCards < 0) {
      return ErrorMessages.negativeCards;
    }

    if (totalCards < 0) {
      return ErrorMessages.negativeCards;
    }

    if (completedCards > totalCards) {
      return ErrorMessages.completedCardsExceedsTotal;
    }

    return null;
  }

  /// Validate mastery level
  /// Returns error message if invalid, null if valid
  static String? validateMasteryLevel(double masteryLevel) {
    if (masteryLevel < 0 || masteryLevel > 1) {
      return ErrorMessages.invalidMasteryLevel;
    }

    return null;
  }

  /// Validate update user progress fields
  /// Throws exception if any field is invalid
  static void validateUpdateUserProgress({
    required String uid,
    required String lessonId,
    required int completedCards,
    required int totalCards,
    required double masteryLevel,
    required int xpEarned,
  }) {
    final uidError = validateUserId(uid);
    if (uidError != null) throw Exception(uidError);

    final lessonIdError = validateLessonId(lessonId);
    if (lessonIdError != null) throw Exception(lessonIdError);

    final cardCountsError = validateCardCounts(
      completedCards: completedCards,
      totalCards: totalCards,
    );
    if (cardCountsError != null) throw Exception(cardCountsError);

    final masteryError = validateMasteryLevel(masteryLevel);
    if (masteryError != null) throw Exception(masteryError);

    final xpError = validateXP(xpEarned);
    if (xpError != null) throw Exception(xpError);
  }
}
