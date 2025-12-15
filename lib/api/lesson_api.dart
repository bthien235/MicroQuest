import 'package:cloud_firestore/cloud_firestore.dart';
import 'dtos/lesson_dto.dart';

/// API layer for Lesson operations with Firestore
/// Returns DTOs instead of Firebase types to isolate Firebase SDK
class LessonApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all lessons
  /// Returns LessonListDto instead of QuerySnapshot
  Future<LessonListDto> getAllLessons() async {
    final snapshot = await _firestore.collection('lessons').get();
    return LessonListDto.fromQuerySnapshot(snapshot);
  }

  /// Get lesson by ID
  /// Returns LessonDataDto instead of DocumentSnapshot
  Future<LessonDataDto> getLessonById(String lessonId) async {
    final doc = await _firestore.collection('lessons').doc(lessonId).get();
    return LessonDataDto.fromFirestore(doc);
  }

  /// Get public lessons
  /// Returns LessonListDto instead of QuerySnapshot
  Future<LessonListDto> getPublicLessons() async {
    final snapshot = await _firestore
        .collection('lessons')
        .where('isPublic', isEqualTo: true)
        .get();
    return LessonListDto.fromQuerySnapshot(snapshot);
  }

  /// Get lessons by creator
  /// Returns LessonListDto instead of QuerySnapshot
  Future<LessonListDto> getLessonsByCreator(String creatorId) async {
    final snapshot = await _firestore
        .collection('lessons')
        .where('creatorId', isEqualTo: creatorId)
        .get();
    return LessonListDto.fromQuerySnapshot(snapshot);
  }

  /// Create new lesson
  /// Returns the created lesson ID
  Future<String> createLesson(Map<String, dynamic> lessonData) async {
    final docRef = await _firestore.collection('lessons').add({
      ...lessonData,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'studyCount': 0,
    });
    return docRef.id;
  }

  /// Update lesson
  Future<void> updateLesson(
    String lessonId,
    Map<String, dynamic> lessonData,
  ) async {
    await _firestore.collection('lessons').doc(lessonId).update({
      ...lessonData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete lesson
  /// Also removes lessonId from all classes and users' savedLessons
  /// AND deletes all cards in the lesson's subcollection
  Future<void> deleteLesson(String lessonId) async {
    final batch = _firestore.batch();
    final lessonRef = _firestore.collection('lessons').doc(lessonId);

    // 1. Delete all cards in the lesson's subcollection
    final cardsSnapshot = await lessonRef.collection('cards').get();
    for (var cardDoc in cardsSnapshot.docs) {
      batch.delete(cardDoc.reference);
    }

    // 2. Delete lesson document
    batch.delete(lessonRef);

    // 3. Remove lessonId from all classes
    final classesSnapshot = await _firestore
        .collection('classes')
        .where('lessonIds', arrayContains: lessonId)
        .get();

    for (var classDoc in classesSnapshot.docs) {
      batch.update(classDoc.reference, {
        'lessonIds': FieldValue.arrayRemove([lessonId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    // 4. Remove lessonId from all users' savedLessons
    final usersSnapshot = await _firestore
        .collection('users')
        .where('savedLessons', arrayContains: lessonId)
        .get();

    for (var userDoc in usersSnapshot.docs) {
      batch.update(userDoc.reference, {
        'savedLessons': FieldValue.arrayRemove([lessonId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    // Commit all changes
    await batch.commit();
  }

  /// Increment study count
  Future<void> incrementStudyCount(String lessonId) async {
    await _firestore.collection('lessons').doc(lessonId).update({
      'studyCount': FieldValue.increment(1),
    });
  }

  /// Search lessons by title
  /// Returns LessonListDto instead of QuerySnapshot
  Future<LessonListDto> searchLessons(String searchTerm) async {
    final snapshot = await _firestore
        .collection('lessons')
        .where('title', isGreaterThanOrEqualTo: searchTerm)
        .where('title', isLessThanOrEqualTo: '$searchTerm\uf8ff')
        .get();
    return LessonListDto.fromQuerySnapshot(snapshot);
  }

  /// Get lessons with pagination
  /// Returns LessonListDto with pagination support
  Future<LessonListDto> getLessonsWithPagination({
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async {
    Query query = _firestore
        .collection('lessons')
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.get();
    return LessonListDto.fromQuerySnapshot(snapshot);
  }

  /// Get lesson stream for real-time updates
  /// Note: Still returns Stream<QuerySnapshot> for real-time functionality
  Stream<QuerySnapshot> getLessonsStream() {
    return _firestore.collection('lessons').snapshots();
  }

  /// Get lesson stream by ID for real-time updates
  /// Note: Still returns Stream<DocumentSnapshot> for real-time functionality
  Stream<DocumentSnapshot> getLessonStream(String lessonId) {
    return _firestore.collection('lessons').doc(lessonId).snapshots();
  }

  /// Get lessons by list of IDs
  /// Returns LessonListDto instead of QuerySnapshot
  Future<LessonListDto> getLessonsByIds(List<String> lessonIds) async {
    if (lessonIds.isEmpty) {
      final emptySnapshot = await _firestore
          .collection('lessons')
          .limit(0)
          .get();
      return LessonListDto.fromQuerySnapshot(emptySnapshot);
    }

    // Firestore has a limit of 10 items per 'whereIn' query
    if (lessonIds.length <= 10) {
      final snapshot = await _firestore
          .collection('lessons')
          .where(FieldPath.documentId, whereIn: lessonIds)
          .get();
      return LessonListDto.fromQuerySnapshot(snapshot);
    } else {
      // For more than 10 IDs, fetch the first 10
      final firstBatch = lessonIds.take(10).toList();
      final snapshot = await _firestore
          .collection('lessons')
          .where(FieldPath.documentId, whereIn: firstBatch)
          .get();
      return LessonListDto.fromQuerySnapshot(snapshot);
    }
  }

  // ============ Card Management ============

  /// Get cards for a lesson
  /// Returns CardListDto instead of QuerySnapshot
  Future<CardListDto> getCards(String lessonId) async {
    final snapshot = await _firestore
        .collection('lessons')
        .doc(lessonId)
        .collection('cards')
        .orderBy('order')
        .get();
    return CardListDto.fromQuerySnapshot(snapshot);
  }

  /// Add cards to a lesson (Batch operation)
  Future<void> addCards(
    String lessonId,
    List<Map<String, dynamic>> cardsData,
  ) async {
    final batch = _firestore.batch();
    final lessonRef = _firestore.collection('lessons').doc(lessonId);
    final cardsCollection = lessonRef.collection('cards');

    for (var cardData in cardsData) {
      final newCardRef = cardsCollection.doc();
      batch.set(newCardRef, {...cardData, 'id': newCardRef.id});
    }

    // Update totalCards in lesson
    batch.update(lessonRef, {
      'totalCards': FieldValue.increment(cardsData.length),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  /// Update a card
  Future<void> updateCard(
    String lessonId,
    String cardId,
    Map<String, dynamic> cardData,
  ) async {
    await _firestore
        .collection('lessons')
        .doc(lessonId)
        .collection('cards')
        .doc(cardId)
        .update(cardData);
  }

  /// Delete a card
  Future<void> deleteCard(String lessonId, String cardId) async {
    final batch = _firestore.batch();
    final lessonRef = _firestore.collection('lessons').doc(lessonId);
    final cardRef = lessonRef.collection('cards').doc(cardId);

    batch.delete(cardRef);

    // Decrement totalCards
    batch.update(lessonRef, {
      'totalCards': FieldValue.increment(-1),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  /// Update lesson with cards (complete replacement)
  Future<void> updateLessonWithCards(
    String lessonId,
    Map<String, dynamic> lessonData,
    List<Map<String, dynamic>> cardsData,
  ) async {
    final batch = _firestore.batch();
    final lessonRef = _firestore.collection('lessons').doc(lessonId);
    final cardsCollection = lessonRef.collection('cards');

    // 1. Update lesson metadata
    batch.update(lessonRef, {
      ...lessonData,
      'updatedAt': FieldValue.serverTimestamp(),
      'totalCards': cardsData.length,
    });

    // 2. Delete all existing cards
    final existingCards = await cardsCollection.get();
    for (var doc in existingCards.docs) {
      batch.delete(doc.reference);
    }

    // 3. Add new/updated cards
    for (var cardData in cardsData) {
      final newCardRef = cardsCollection.doc();
      batch.set(newCardRef, {...cardData, 'id': newCardRef.id});
    }

    await batch.commit();
  }

  /// Generate a unique 6-digit share code for a lesson
  /// Sử dụng CodeGeneratorApi để đảm bảo không trùng với các collection khác
  Future<String> generateShareCode(String lessonId, {String? uniqueCode}) async {
    // Nếu đã có code từ CodeGeneratorApi, sử dụng luôn
    final String code;
    
    if (uniqueCode != null) {
      code = uniqueCode;
    } else {
      // Fallback: tạo code và chỉ check trong lessons
      code = await _generateFallbackCode();
    }

    // Update the lesson with the share code
    await _firestore.collection('lessons').doc(lessonId).update({
      'shareCode': code,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return code;
  }

  /// Fallback method để sinh mã khi không có CodeGeneratorApi
  Future<String> _generateFallbackCode() async {
    while (true) {
      final random = DateTime.now().millisecondsSinceEpoch % 900000;
      final code = (100000 + random).toString();

      final existing = await _firestore
          .collection('lessons')
          .where('shareCode', isEqualTo: code)
          .get();

      if (existing.docs.isEmpty) {
        return code;
      }
      
      await Future.delayed(const Duration(milliseconds: 10));
    }
  }

  /// Get lesson ID by share code
  Future<String?> getLessonByShareCode(String code) async {
    final result = await _firestore
        .collection('lessons')
        .where('shareCode', isEqualTo: code)
        .limit(1)
        .get();

    if (result.docs.isEmpty) {
      return null;
    }

    return result.docs.first.id;
  }
}
