import 'package:microquest/models/suggested_lesson_model.dart';

/// Model representing the complete AI suggestion result
class AISuggestionResult {
  final String suggestedClassName;
  final String suggestedDescription;
  final List<SuggestedLesson> suggestedLessons;

  AISuggestionResult({
    required this.suggestedClassName,
    required this.suggestedDescription,
    required this.suggestedLessons,
  });

  /// Create from JSON
  factory AISuggestionResult.fromJson(Map<String, dynamic> json) {
    return AISuggestionResult(
      suggestedClassName: json['suggestedClassName'] as String? ?? '',
      suggestedDescription: json['suggestedDescription'] as String? ?? '',
      suggestedLessons: (json['suggestedLessons'] as List<dynamic>?)
              ?.map((e) => SuggestedLesson.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'suggestedClassName': suggestedClassName,
      'suggestedDescription': suggestedDescription,
      'suggestedLessons': suggestedLessons.map((e) => e.toJson()).toList(),
    };
  }

  /// Create a copy with updated fields
  AISuggestionResult copyWith({
    String? suggestedClassName,
    String? suggestedDescription,
    List<SuggestedLesson>? suggestedLessons,
  }) {
    return AISuggestionResult(
      suggestedClassName: suggestedClassName ?? this.suggestedClassName,
      suggestedDescription: suggestedDescription ?? this.suggestedDescription,
      suggestedLessons: suggestedLessons ?? this.suggestedLessons,
    );
  }

  /// Get the total number of lessons
  int get lessonCount => suggestedLessons.length;

  /// Get the number of existing lessons
  int get existingLessonCount =>
      suggestedLessons.where((l) => l.isExisting).length;

  /// Get the number of new lessons
  int get newLessonCount =>
      suggestedLessons.where((l) => !l.isExisting).length;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AISuggestionResult) return false;

    // Compare lists element by element
    if (suggestedLessons.length != other.suggestedLessons.length) return false;
    for (int i = 0; i < suggestedLessons.length; i++) {
      if (suggestedLessons[i] != other.suggestedLessons[i]) return false;
    }

    return other.suggestedClassName == suggestedClassName &&
        other.suggestedDescription == suggestedDescription;
  }

  @override
  int get hashCode {
    return suggestedClassName.hashCode ^
        suggestedDescription.hashCode ^
        suggestedLessons.hashCode;
  }

  @override
  String toString() {
    return 'AISuggestionResult(className: $suggestedClassName, lessonCount: $lessonCount)';
  }
}
