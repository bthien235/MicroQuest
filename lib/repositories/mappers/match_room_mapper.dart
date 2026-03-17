import 'package:cloud_firestore/cloud_firestore.dart';
import '../../api/dtos/match_room_dto.dart';
import '../../models/match_room_model.dart';

/// Mapper cho phòng match - chuyển đổi DTO ↔ Model
class MatchRoomMapper {
  /// Convert DTO sang Model
  static MatchRoomModel fromDto(MatchRoomDataDto dto) {
    final data = dto.data;
    return MatchRoomModel(
      id: dto.id,
      lessonId: data['lessonId'] ?? '',
      lessonTitle: data['lessonTitle'] ?? '',
      hostId: data['hostId'] ?? '',
      hostName: data['hostName'] ?? '',
      roomCode: data['roomCode'] ?? '',
      cardCount: data['cardCount'] ?? 6,
      gameDuration: data['gameDuration'] ?? 60,
      status: _parseStatus(data['status']),
      participants: [],
      createdAt: _parseTimestamp(data['createdAt']),
      startedAt: data['startedAt'] != null 
          ? _parseTimestamp(data['startedAt']) 
          : null,
      finishedAt: data['finishedAt'] != null 
          ? _parseTimestamp(data['finishedAt']) 
          : null,
    );
  }

  /// Convert participant map sang Model
  static MatchParticipant participantFromMap(
    String oderId,
    Map<String, dynamic> data,
  ) {
    return MatchParticipant(
      oderId: oderId,
      userId: data['userId'] ?? '',
      displayName: data['displayName'] ?? '',
      avatarUrl: data['avatarUrl'],
      score: data['score'] ?? 0,
      matchedPairs: data['matchedPairs'] ?? 0,
      isFinished: data['isFinished'] ?? false,
      joinedAt: _parseTimestamp(data['joinedAt']),
    );
  }

  /// Parse status string sang enum
  static MatchRoomStatus _parseStatus(String? status) {
    switch (status) {
      case 'waiting':
        return MatchRoomStatus.waiting;
      case 'started':
        return MatchRoomStatus.started;
      case 'finished':
        return MatchRoomStatus.finished;
      default:
        return MatchRoomStatus.waiting;
    }
  }

  /// Parse Firestore Timestamp sang DateTime
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }
    return DateTime.now();
  }
}
