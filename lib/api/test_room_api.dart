import 'package:cloud_firestore/cloud_firestore.dart';
import 'dtos/test_room_dto.dart';

/// API layer cho phòng test với Firestore
class TestRoomApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Tạo phòng test mới
  Future<String> createRoom(Map<String, dynamic> roomData) async {
    final docRef = await _firestore.collection('testRooms').add({
      ...roomData,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  /// Lấy phòng test theo ID
  Future<TestRoomDataDto> getRoomById(String roomId) async {
    final doc = await _firestore.collection('testRooms').doc(roomId).get();
    return TestRoomDataDto.fromFirestore(doc);
  }

  /// Lấy phòng test theo mã code
  Future<TestRoomDataDto?> getRoomByCode(String code) async {
    final snapshot = await _firestore
        .collection('testRooms')
        .where('roomCode', isEqualTo: code)
        .where('status', isEqualTo: 'waiting')
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return TestRoomDataDto.fromQueryDoc(snapshot.docs.first);
  }

  /// Stream phòng test (realtime)
  Stream<DocumentSnapshot> getRoomStream(String roomId) {
    return _firestore.collection('testRooms').doc(roomId).snapshots();
  }

  /// Stream danh sách người tham gia (realtime)
  Stream<QuerySnapshot> getParticipantsStream(String roomId) {
    return _firestore
        .collection('testRooms')
        .doc(roomId)
        .collection('participants')
        .orderBy('score', descending: true)
        .snapshots();
  }

  /// Thêm người tham gia vào phòng
  Future<String> addParticipant(
    String roomId,
    Map<String, dynamic> participantData,
  ) async {
    final docRef = await _firestore
        .collection('testRooms')
        .doc(roomId)
        .collection('participants')
        .add({
      ...participantData,
      'joinedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  /// Cập nhật điểm người tham gia
  Future<void> updateParticipantScore(
    String roomId,
    String oderId,
    Map<String, dynamic> scoreData,
  ) async {
    await _firestore
        .collection('testRooms')
        .doc(roomId)
        .collection('participants')
        .doc(oderId)
        .update(scoreData);
  }

  /// Cập nhật trạng thái phòng
  Future<void> updateRoomStatus(String roomId, String status) async {
    final updateData = <String, dynamic>{'status': status};
    if (status == 'started') {
      updateData['startedAt'] = FieldValue.serverTimestamp();
    } else if (status == 'finished') {
      updateData['finishedAt'] = FieldValue.serverTimestamp();
    }
    await _firestore.collection('testRooms').doc(roomId).update(updateData);
  }

  /// Xóa phòng test
  Future<void> deleteRoom(String roomId) async {
    final batch = _firestore.batch();
    final roomRef = _firestore.collection('testRooms').doc(roomId);
    
    // Xóa tất cả participants
    final participants = await roomRef.collection('participants').get();
    for (var doc in participants.docs) {
      batch.delete(doc.reference);
    }
    
    // Xóa room
    batch.delete(roomRef);
    await batch.commit();
  }

  /// Tạo mã phòng unique
  /// Nếu có uniqueCode từ CodeGeneratorApi, sử dụng luôn
  /// Nếu không, fallback về logic cũ (chỉ check trong testRooms)
  Future<String> generateRoomCode({String? uniqueCode}) async {
    if (uniqueCode != null) {
      return uniqueCode;
    }
    
    // Fallback: logic cũ
    const maxAttempts = 10;
    
    for (int i = 0; i < maxAttempts; i++) {
      final random = DateTime.now().millisecondsSinceEpoch % 900000;
      final code = (100000 + random).toString();
      
      final existing = await _firestore
          .collection('testRooms')
          .where('roomCode', isEqualTo: code)
          .where('status', isEqualTo: 'waiting')
          .get();
      
      if (existing.docs.isEmpty) {
        return code;
      }
      
      await Future.delayed(const Duration(milliseconds: 10));
    }
    throw Exception('Không thể tạo mã phòng');
  }

  /// Rời phòng
  Future<void> leaveRoom(String roomId, String oderId) async {
    await _firestore
        .collection('testRooms')
        .doc(roomId)
        .collection('participants')
        .doc(oderId)
        .delete();
  }
}
