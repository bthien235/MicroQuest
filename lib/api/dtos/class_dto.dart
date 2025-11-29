import 'package:cloud_firestore/cloud_firestore.dart';

/// Data Transfer Object for class data from Firestore
/// Isolates Firebase types from business logic
class ClassDataDto {
  final String id;
  final Map<String, dynamic> data;

  ClassDataDto({required this.id, required this.data});

  /// Create DTO from Firestore DocumentSnapshot
  factory ClassDataDto.fromFirestore(DocumentSnapshot doc) {
    return ClassDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  /// Create DTO from QueryDocumentSnapshot
  factory ClassDataDto.fromQueryDoc(QueryDocumentSnapshot doc) {
    return ClassDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  @override
  String toString() {
    return 'ClassDataDto(id: $id, name: ${data['name']})';
  }
}

/// Data Transfer Object for a list of classes with pagination support
class ClassListDto {
  final List<ClassDataDto> classes;
  final DocumentSnapshot? lastDocument;

  ClassListDto({required this.classes, this.lastDocument});

  /// Create DTO from Firestore QuerySnapshot
  factory ClassListDto.fromQuerySnapshot(QuerySnapshot snapshot) {
    final classes = snapshot.docs
        .map((doc) => ClassDataDto.fromQueryDoc(doc))
        .toList();

    final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

    return ClassListDto(classes: classes, lastDocument: lastDoc);
  }

  /// Check if there are more classes to load
  bool get hasMore => lastDocument != null;

  /// Get the count of classes
  int get count => classes.length;

  @override
  String toString() {
    return 'ClassListDto(count: $count, hasMore: $hasMore)';
  }
}
