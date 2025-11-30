import 'package:cloud_firestore/cloud_firestore.dart';
import 'dtos/mission_dto.dart';

/// API layer for Mission operations with Firestore
/// Returns DTOs instead of Firebase types to isolate Firebase SDK
class MissionApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all missions
  Future<List<MissionDto>> getAllMissions() async {
    final snapshot = await _firestore
        .collection('missions')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => MissionDto.fromFirestore(doc)).toList();
  }

  /// Get mission by ID
  Future<MissionDto> getMissionById(String missionId) async {
    final doc = await _firestore.collection('missions').doc(missionId).get();
    
    if (!doc.exists) {
      throw Exception('Không tìm thấy nhiệm vụ');
    }

    return MissionDto.fromFirestore(doc);
  }

  /// Create new mission
  Future<String> createMission(Map<String, dynamic> missionData) async {
    final docRef = await _firestore.collection('missions').add({
      ...missionData,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  /// Create multiple missions at once (for multi-class missions)
  /// Returns list of created mission IDs
  Future<List<String>> createMultipleMissions(
    List<Map<String, dynamic>> missionsData,
  ) async {
    final List<String> createdIds = [];

    // Sử dụng batch write để tạo nhiều missions cùng lúc (tối đa 500)
    final batch = _firestore.batch();
    final timestamp = FieldValue.serverTimestamp();

    for (final missionData in missionsData) {
      final docRef = _firestore.collection('missions').doc();
      batch.set(docRef, {
        ...missionData,
        'createdAt': timestamp,
        'updatedAt': timestamp,
      });
      createdIds.add(docRef.id);
    }

    await batch.commit();
    return createdIds;
  }

  /// Update mission
  Future<void> updateMission(
    String missionId,
    Map<String, dynamic> missionData,
  ) async {
    await _firestore.collection('missions').doc(missionId).update({
      ...missionData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete mission
  Future<void> deleteMission(String missionId) async {
    await _firestore.collection('missions').doc(missionId).delete();
  }

  /// Get missions by type
  Future<List<MissionDto>> getMissionsByType(String type) async {
    final snapshot = await _firestore
        .collection('missions')
        .where('type', isEqualTo: type)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => MissionDto.fromFirestore(doc)).toList();
  }

  /// Get missions by scope
  Future<List<MissionDto>> getMissionsByScope(String scope) async {
    final snapshot = await _firestore
        .collection('missions')
        .where('scope', isEqualTo: scope)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => MissionDto.fromFirestore(doc)).toList();
  }

  /// Get active missions
  Future<List<MissionDto>> getActiveMissions() async {
    final snapshot = await _firestore
        .collection('missions')
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => MissionDto.fromFirestore(doc)).toList();
  }

  /// Toggle mission active status
  Future<void> toggleMissionStatus(String missionId, bool isActive) async {
    await _firestore.collection('missions').doc(missionId).update({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get global missions (scope=global, isActive=true)
  /// Sort ở client-side để tránh cần composite index
  Future<List<MissionDto>> getGlobalMissions() async {
    final snapshot = await _firestore
        .collection('missions')
        .where('scope', isEqualTo: 'global')
        .where('isActive', isEqualTo: true)
        .get();

    final missions =
        snapshot.docs.map((doc) => MissionDto.fromFirestore(doc)).toList();

    // Sort ở client-side
    missions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return missions;
  }

  /// Get class missions (scope=class, classIds arrayContainsAny userClassIds, isActive=true)
  /// Firestore không hỗ trợ arrayContainsAny + nhiều where, nên query đơn giản hơn
  Future<List<MissionDto>> getClassMissions(List<String> classIds) async {
    if (classIds.isEmpty) return [];

    // Query chỉ với scope và isActive, filter classIds ở client
    final snapshot = await _firestore
        .collection('missions')
        .where('scope', isEqualTo: 'class')
        .where('isActive', isEqualTo: true)
        .get();

    final missions =
        snapshot.docs.map((doc) => MissionDto.fromFirestore(doc)).toList();

    // Filter classIds ở client-side
    final filtered = missions.where((m) {
      return m.classIds.any((id) => classIds.contains(id));
    }).toList();

    // Sort ở client-side
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  /// Get lesson missions (scope=lesson, lessonIds arrayContainsAny userLessonIds, isActive=true)
  /// Firestore không hỗ trợ arrayContainsAny + nhiều where, nên query đơn giản hơn
  Future<List<MissionDto>> getLessonMissions(List<String> lessonIds) async {
    if (lessonIds.isEmpty) return [];

    // Query chỉ với scope và isActive, filter lessonIds ở client
    final snapshot = await _firestore
        .collection('missions')
        .where('scope', isEqualTo: 'lesson')
        .where('isActive', isEqualTo: true)
        .get();

    final missions =
        snapshot.docs.map((doc) => MissionDto.fromFirestore(doc)).toList();

    // Filter lessonIds ở client-side
    final filtered = missions.where((m) {
      return m.lessonIds.any((id) => lessonIds.contains(id));
    }).toList();

    // Sort ở client-side
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }
}
