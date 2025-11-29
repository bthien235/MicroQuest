class CardModel {
  final String id;
  final String front;
  final String back;
  final String? imageURL;
  final int order;
  final String difficulty;

  CardModel({
    required this.id,
    required this.front,
    required this.back,
    this.imageURL,
    required this.order,
    required this.difficulty,
  });

  // Create from JSON
  factory CardModel.fromJson(Map<String, dynamic> json) {
    return CardModel(
      id: json['id'] ?? '',
      front: json['front'] ?? '',
      back: json['back'] ?? '',
      imageURL: json['imageURL'],
      order: json['order'] ?? 0,
      difficulty: json['difficulty'] ?? 'easy',
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'front': front,
      'back': back,
      'imageURL': imageURL,
      'order': order,
      'difficulty': difficulty,
    };
  }
}
