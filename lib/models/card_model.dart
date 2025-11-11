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
}
