import 'package:microquest/models/suggested_card_model.dart';

/// Model representing the AI suggestion result for a single lesson/study set
class LessonSuggestionResult {
  final String suggestedTitle;
  final String suggestedDescription;
  final List<SuggestedCard> suggestedCards;

  LessonSuggestionResult({
    required this.suggestedTitle,
    required this.suggestedDescription,
    required this.suggestedCards,
  });

  /// Create from JSON
  factory LessonSuggestionResult.fromJson(Map<String, dynamic> json) {
    return LessonSuggestionResult(
      suggestedTitle: json['suggestedTitle'] as String? ?? '',
      suggestedDescription: json['suggestedDescription'] as String? ?? '',
      suggestedCards: (json['suggestedCards'] as List<dynamic>?)
              ?.map((e) => SuggestedCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'suggestedTitle': suggestedTitle,
      'suggestedDescription': suggestedDescription,
      'suggestedCards': suggestedCards.map((e) => e.toJson()).toList(),
    };
  }

  /// Create a copy with updated fields
  LessonSuggestionResult copyWith({
    String? suggestedTitle,
    String? suggestedDescription,
    List<SuggestedCard>? suggestedCards,
  }) {
    return LessonSuggestionResult(
      suggestedTitle: suggestedTitle ?? this.suggestedTitle,
      suggestedDescription: suggestedDescription ?? this.suggestedDescription,
      suggestedCards: suggestedCards ?? this.suggestedCards,
    );
  }

  /// Get the total number of cards
  int get cardCount => suggestedCards.length;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LessonSuggestionResult) return false;

    if (suggestedCards.length != other.suggestedCards.length) return false;
    for (int i = 0; i < suggestedCards.length; i++) {
      if (suggestedCards[i] != other.suggestedCards[i]) return false;
    }

    return other.suggestedTitle == suggestedTitle &&
        other.suggestedDescription == suggestedDescription;
  }

  @override
  int get hashCode {
    return suggestedTitle.hashCode ^
        suggestedDescription.hashCode ^
        suggestedCards.hashCode;
  }

  @override
  String toString() {
    return 'LessonSuggestionResult(title: $suggestedTitle, cardCount: $cardCount)';
  }
}
