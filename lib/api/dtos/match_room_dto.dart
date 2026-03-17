import 'package:cloud_firestore/cloud_firestore.dart';

/// DTO cho dữ liệu phòng match từ Firestore
class MatchRoomDataDto {
  final String id;
  final Map<String, dynamic> data;

  MatchRoomDataDto({required this.id, required this.data});

  factory MatchRoomDataDto.fromFirestore(DocumentSnapshot doc) {
    return MatchRoomDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  factory MatchRoomDataDto.fromQueryDoc(QueryDocumentSnapshot doc) {
    return MatchRoomDataDto(
      id: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }
}

/// DTO cho người tham gia match
class MatchParticipantDataDto {
  final String oderId;
  final Map<String, dynamic> data;

  MatchParticipantDataDto({required this.oderId, required this.data});

  factory MatchParticipantDataDto.fromQueryDoc(QueryDocumentSnapshot doc) {
    return MatchParticipantDataDto(
      oderId: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }
}
