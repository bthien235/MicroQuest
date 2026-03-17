import 'package:microquest/models/suggested_card_model.dart';

/// Model representing a suggested lesson from AI
class SuggestedLesson {
  final String? existingLessonId; // null if new lesson
  final String title;
  final String description;
  final List<SuggestedCard> cards;
  final double matchScore; // 0-100, only for existing
  final bool isExisting;

  SuggestedLesson({
    this.existingLessonId,
    required this.title,
    required this.description,
    required this.cards,
    required this.matchScore,
    required this.isExisting,
  });

  /// Create from JSON
  factory SuggestedLesson.fromJson(Map<String, dynamic> json) {
    return SuggestedLesson(
      existingLessonId: json['existingLessonId'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      cards: (json['cards'] as List<dynamic>?)
              ?.map((e) => SuggestedCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      matchScore: (json['matchScore'] as num?)?.toDouble() ?? 0.0,
      isExisting: json['isExisting'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'existingLessonId': existingLessonId,
      'title': title,
      'description': description,
      'cards': cards.map((e) => e.toJson()).toList(),
      'matchScore': matchScore,
      'isExisting': isExisting,
    };
  }

  /// Create a copy with updated fields
  SuggestedLesson copyWith({
    String? existingLessonId,
    String? title,
    String? description,
    List<SuggestedCard>? cards,
    double? matchScore,
    bool? isExisting,
  }) {
    return SuggestedLesson(
      existingLessonId: existingLessonId ?? this.existingLessonId,
      title: title ?? this.title,
      description: description ?? this.description,
      cards: cards ?? this.cards,
      matchScore: matchScore ?? this.matchScore,
      isExisting: isExisting ?? this.isExisting,
    );
  }

  /// Get the number of cards
  int get cardCount => cards.length;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SuggestedLesson) return false;

    // Compare lists element by element
    if (cards.length != other.cards.length) return false;
    for (int i = 0; i < cards.length; i++) {
      if (cards[i] != other.cards[i]) return false;
    }

    return other.existingLessonId == existingLessonId &&
        other.title == title &&
        other.description == description &&
        other.matchScore == matchScore &&
        other.isExisting == isExisting;
  }

  @override
  int get hashCode {
    return existingLessonId.hashCode ^
        title.hashCode ^
        description.hashCode ^
        cards.hashCode ^
        matchScore.hashCode ^
        isExisting.hashCode;
  }

  @override
  String toString() {
    return 'SuggestedLesson(title: $title, isExisting: $isExisting, cardCount: $cardCount)';
  }
}
