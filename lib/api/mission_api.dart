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
}
