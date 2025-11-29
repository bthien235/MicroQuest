class LessonModel {
  final String id;
  final String title;
  final String description;
  final String creatorId;
  final bool isPublic;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int totalCards;
  final int studyCount;
  final List<String> tags;
  final String? shareCode;

  LessonModel({
    required this.id,
    required this.title,
    required this.description,
    required this.creatorId,
    required this.isPublic,
    required this.createdAt,
    required this.updatedAt,
    required this.totalCards,
    required this.studyCount,
    required this.tags,
    this.shareCode,
  });

  // Create a copy with updated fields
  LessonModel copyWith({
    String? id,
    String? title,
    String? description,
    String? creatorId,
    bool? isPublic,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? totalCards,
    int? studyCount,
    List<String>? tags,
    String? shareCode,
  }) {
    return LessonModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      creatorId: creatorId ?? this.creatorId,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      totalCards: totalCards ?? this.totalCards,
      studyCount: studyCount ?? this.studyCount,
      tags: tags ?? this.tags,
      shareCode: shareCode ?? this.shareCode,
    );
  }

  @override
  String toString() {
    return 'LessonModel(id: $id, title: $title, creatorId: $creatorId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LessonModel &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.creatorId == creatorId &&
        other.isPublic == isPublic &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.totalCards == totalCards &&
        other.studyCount == studyCount &&
        other.tags == tags &&
        other.shareCode == shareCode;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        creatorId.hashCode ^
        isPublic.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        totalCards.hashCode ^
        studyCount.hashCode ^
        tags.hashCode ^
        shareCode.hashCode;
  }
}
