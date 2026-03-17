import 'package:cloud_firestore/cloud_firestore.dart';

/// Data Transfer Object for lesson data from Firestore
/// Isolates Firebase types from business logic
class LessonDataDto {
  final String id;
  final Map<String, dynamic> data;

  LessonDataDto({required this.id, required this.data});

  /// Create DTO from Firestore DocumentSnapshot
  factory LessonDataDto.fromFirestore(DocumentSnapshot doc) {
    return LessonDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  /// Create DTO from QueryDocumentSnapshot
  factory LessonDataDto.fromQueryDoc(QueryDocumentSnapshot doc) {
    return LessonDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  @override
  String toString() {
    return 'LessonDataDto(id: $id, title: ${data['title']})';
  }
}

/// Data Transfer Object for a list of lessons with pagination support
class LessonListDto {
  final List<LessonDataDto> lessons;
  final DocumentSnapshot? lastDocument;

  LessonListDto({required this.lessons, this.lastDocument});

  /// Create DTO from Firestore QuerySnapshot
  factory LessonListDto.fromQuerySnapshot(QuerySnapshot snapshot) {
    final lessons = snapshot.docs
        .map((doc) => LessonDataDto.fromQueryDoc(doc))
        .toList();

    final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

    return LessonListDto(lessons: lessons, lastDocument: lastDoc);
  }

  /// Check if there are more lessons to load
  bool get hasMore => lastDocument != null;

  /// Get the count of lessons
  int get count => lessons.length;

  @override
  String toString() {
    return 'LessonListDto(count: $count, hasMore: $hasMore)';
  }
}

/// Data Transfer Object for card data
class CardDataDto {
  final String id;
  final Map<String, dynamic> data;

  CardDataDto({required this.id, required this.data});

  /// Create DTO from Firestore DocumentSnapshot
  factory CardDataDto.fromFirestore(DocumentSnapshot doc) {
    return CardDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  /// Create DTO from QueryDocumentSnapshot
  factory CardDataDto.fromQueryDoc(QueryDocumentSnapshot doc) {
    return CardDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  @override
  String toString() {
    return 'CardDataDto(id: $id)';
  }
}

/// Data Transfer Object for a list of cards
class CardListDto {
  final List<CardDataDto> cards;

  CardListDto({required this.cards});

  /// Create DTO from Firestore QuerySnapshot
  factory CardListDto.fromQuerySnapshot(QuerySnapshot snapshot) {
    final cards = snapshot.docs
        .map((doc) => CardDataDto.fromQueryDoc(doc))
        .toList();

    return CardListDto(cards: cards);
  }

  /// Get the count of cards
  int get count => cards.length;

  @override
  String toString() {
    return 'CardListDto(count: $count)';
  }
}
