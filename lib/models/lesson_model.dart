class LessonModel {
  final String id;
  final String title;
  final String description;
  final String creatorId;
  final String category;
  final bool isPublic;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int totalCards;
  final int studyCount;
  final List<String> tags;

  LessonModel({
    required this.id,
    required this.title,
    required this.description,
    required this.creatorId,
    required this.category,
    required this.isPublic,
    required this.createdAt,
    required this.updatedAt,
    required this.totalCards,
    required this.studyCount,
    required this.tags,
  });
}
