import 'package:cloud_firestore/cloud_firestore.dart';

/// DTO cho dữ liệu phòng test từ Firestore
class TestRoomDataDto {
  final String id;
  final Map<String, dynamic> data;

  TestRoomDataDto({required this.id, required this.data});

  factory TestRoomDataDto.fromFirestore(DocumentSnapshot doc) {
    return TestRoomDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  factory TestRoomDataDto.fromQueryDoc(QueryDocumentSnapshot doc) {
    return TestRoomDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }
}

/// DTO cho danh sách phòng test
class TestRoomListDto {
  final List<TestRoomDataDto> rooms;

  TestRoomListDto({required this.rooms});

  factory TestRoomListDto.fromQuerySnapshot(QuerySnapshot snapshot) {
    final rooms = snapshot.docs
        .map((doc) => TestRoomDataDto.fromQueryDoc(doc))
        .toList();
    return TestRoomListDto(rooms: rooms);
  }

  int get count => rooms.length;
}

/// DTO cho người tham gia
class ParticipantDataDto {
  final String oderId;
  final Map<String, dynamic> data;

  ParticipantDataDto({required this.oderId, required this.data});

  factory ParticipantDataDto.fromQueryDoc(QueryDocumentSnapshot doc) {
    return ParticipantDataDto(
      oderId: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }
}
