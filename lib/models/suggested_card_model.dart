/// Model representing a suggested flashcard from AI
class SuggestedCard {
  final String front;
  final String back;

  SuggestedCard({
    required this.front,
    required this.back,
  });

  /// Create from JSON
  factory SuggestedCard.fromJson(Map<String, dynamic> json) {
    return SuggestedCard(
      front: json['front'] as String? ?? '',
      back: json['back'] as String? ?? '',
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'front': front,
      'back': back,
    };
  }

  /// Create a copy with updated fields
  SuggestedCard copyWith({
    String? front,
    String? back,
  }) {
    return SuggestedCard(
      front: front ?? this.front,
      back: back ?? this.back,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SuggestedCard &&
        other.front == front &&
        other.back == back;
  }

  @override
  int get hashCode => front.hashCode ^ back.hashCode;

  @override
  String toString() => 'SuggestedCard(front: $front, back: $back)';
}
