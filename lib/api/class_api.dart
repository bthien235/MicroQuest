import 'package:cloud_firestore/cloud_firestore.dart';
import 'dtos/class_dto.dart';

/// API layer for Class operations with Firestore
/// Returns DTOs instead of Firebase types to isolate Firebase SDK
class ClassApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all classes
  /// Returns ClassListDto instead of QuerySnapshot
  Future<ClassListDto> getAllClasses() async {
    final snapshot = await _firestore.collection('classes').get();
    return ClassListDto.fromQuerySnapshot(snapshot);
  }

  /// Get class by ID
  /// Returns ClassDataDto instead of DocumentSnapshot
  Future<ClassDataDto> getClassById(String classId) async {
    final doc = await _firestore.collection('classes').doc(classId).get();
    return ClassDataDto.fromFirestore(doc);
  }

  /// Get classes by teacher
  /// Returns ClassListDto instead of QuerySnapshot
  Future<ClassListDto> getClassesByTeacher(String teacherId) async {
    final snapshot = await _firestore
        .collection('classes')
        .where('teacherId', isEqualTo: teacherId)
        .get();
    return ClassListDto.fromQuerySnapshot(snapshot);
  }

  /// Get classes where user is a member
  /// Returns ClassListDto instead of QuerySnapshot
  Future<ClassListDto> getClassesByMember(String memberId) async {
    final snapshot = await _firestore
        .collection('classes')
        .where('memberIds', arrayContains: memberId)
        .get();
    return ClassListDto.fromQuerySnapshot(snapshot);
  }

  /// Get active classes
  /// Returns ClassListDto instead of QuerySnapshot
  Future<ClassListDto> getActiveClasses() async {
    final snapshot = await _firestore
        .collection('classes')
        .where('isActive', isEqualTo: true)
        .get();
    return ClassListDto.fromQuerySnapshot(snapshot);
  }

  /// Create new class
  /// Returns the created class ID
  Future<String> createClass(Map<String, dynamic> classData) async {
    final docRef = await _firestore.collection('classes').add({
      ...classData,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  /// Update class
  Future<void> updateClass(
    String classId,
    Map<String, dynamic> classData,
  ) async {
    await _firestore.collection('classes').doc(classId).update({
      ...classData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete class
  Future<void> deleteClass(String classId) async {
    await _firestore.collection('classes').doc(classId).delete();
  }

  /// Add member to class
  Future<void> addMemberToClass(String classId, String memberId) async {
    await _firestore.collection('classes').doc(classId).update({
      'memberIds': FieldValue.arrayUnion([memberId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Remove member from class
  Future<void> removeMemberFromClass(String classId, String memberId) async {
    await _firestore.collection('classes').doc(classId).update({
      'memberIds': FieldValue.arrayRemove([memberId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Add lesson to class
  Future<void> addLessonToClass(String classId, String lessonId) async {
    await _firestore.collection('classes').doc(classId).update({
      'lessonIds': FieldValue.arrayUnion([lessonId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Remove lesson from class
  Future<void> removeLessonFromClass(String classId, String lessonId) async {
    await _firestore.collection('classes').doc(classId).update({
      'lessonIds': FieldValue.arrayRemove([lessonId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update class status (activate/deactivate)
  Future<void> updateClassStatus(String classId, bool isActive) async {
    await _firestore.collection('classes').doc(classId).update({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Search classes by name
  /// Returns ClassListDto instead of QuerySnapshot
  Future<ClassListDto> searchClasses(String searchTerm) async {
    final snapshot = await _firestore
        .collection('classes')
        .where('name', isGreaterThanOrEqualTo: searchTerm)
        .where('name', isLessThanOrEqualTo: '$searchTerm\uf8ff')
        .get();
    return ClassListDto.fromQuerySnapshot(snapshot);
  }

  /// Get classes with pagination
  /// Returns ClassListDto with pagination support
  Future<ClassListDto> getClassesWithPagination({
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async {
    Query query = _firestore
        .collection('classes')
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.get();
    return ClassListDto.fromQuerySnapshot(snapshot);
  }

  /// Get classes stream for real-time updates
  /// Note: Still returns Stream<QuerySnapshot> for real-time functionality
  Stream<QuerySnapshot> getClassesStream() {
    return _firestore.collection('classes').snapshots();
  }

  /// Get class stream by ID for real-time updates
  /// Note: Still returns Stream<DocumentSnapshot> for real-time functionality
  Stream<DocumentSnapshot> getClassStream(String classId) {
    return _firestore.collection('classes').doc(classId).snapshots();
  }

  /// Get classes by teacher stream for real-time updates
  /// Note: Still returns Stream<QuerySnapshot> for real-time functionality
  Stream<QuerySnapshot> getClassesByTeacherStream(String teacherId) {
    return _firestore
        .collection('classes')
        .where('teacherId', isEqualTo: teacherId)
        .snapshots();
  }

  /// Get classes where user is a member stream for real-time updates
  /// Note: Still returns Stream<QuerySnapshot> for real-time functionality
  Stream<QuerySnapshot> getClassesByMemberStream(String memberId) {
    return _firestore
        .collection('classes')
        .where('memberIds', arrayContains: memberId)
        .snapshots();
  }

  /// Generate a unique 6-digit share code for a class
  /// Sử dụng CodeGeneratorApi để đảm bảo không trùng với các collection khác
  Future<String> generateShareCode(String classId, {String? uniqueCode}) async {
    // Nếu đã có code từ CodeGeneratorApi, sử dụng luôn
    final String code;
    
    if (uniqueCode != null) {
      code = uniqueCode;
    } else {
      // Fallback: tạo code và chỉ check trong classes
      code = await _generateFallbackCode();
    }

    // Update the class with the share code
    await _firestore.collection('classes').doc(classId).update({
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
          .collection('classes')
          .where('shareCode', isEqualTo: code)
          .get();

      if (existing.docs.isEmpty) {
        return code;
      }
      
      await Future.delayed(const Duration(milliseconds: 10));
    }
  }

  /// Get class ID by share code
  Future<String?> getClassByShareCode(String code) async {
    final result = await _firestore
        .collection('classes')
        .where('shareCode', isEqualTo: code)
        .limit(1)
        .get();

    if (result.docs.isEmpty) {
      return null;
    }

    return result.docs.first.id;
  }

  /// Remove lesson from all classes that contain it
  Future<void> removeLessonFromAllClasses(String lessonId) async {
    final snapshot = await _firestore
        .collection('classes')
        .where('lessonIds', arrayContains: lessonId)
        .get();

    // Use batch write for better performance
    final batch = _firestore.batch();

    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {
        'lessonIds': FieldValue.arrayRemove([lessonId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }
}
