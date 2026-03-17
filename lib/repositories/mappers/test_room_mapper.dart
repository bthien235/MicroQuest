import 'package:cloud_firestore/cloud_firestore.dart';
import '../../api/dtos/test_room_dto.dart';
import '../../models/test_room_model.dart';

/// Mapper cho TestRoom DTO ↔ Model
class TestRoomMapper {
  /// Convert DTO to Model
  static TestRoomModel fromDto(TestRoomDataDto dto) {
    final data = dto.data;
    return TestRoomModel(
      id: dto.id,
      lessonId: data['lessonId'] ?? '',
      lessonTitle: data['lessonTitle'] ?? '',
      hostId: data['hostId'] ?? '',
      hostName: data['hostName'] ?? '',
      roomCode: data['roomCode'] ?? '',
      questionCount: data['questionCount'] ?? 10,
      timePerQuestion: data['timePerQuestion'] ?? 30,
      status: _parseStatus(data['status']),
      participants: [],
      createdAt: _parseTimestamp(data['createdAt']),
      startedAt: _parseNullableTimestamp(data['startedAt']),
      finishedAt: _parseNullableTimestamp(data['finishedAt']),
    );
  }

  /// Convert Model to Map for Firestore
  static Map<String, dynamic> toMap(TestRoomModel model) {
    return {
      'lessonId': model.lessonId,
      'lessonTitle': model.lessonTitle,
      'hostId': model.hostId,
      'hostName': model.hostName,
      'roomCode': model.roomCode,
      'questionCount': model.questionCount,
      'timePerQuestion': model.timePerQuestion,
      'status': model.status.name,
    };
  }

  /// Parse participant from Firestore data
  static TestParticipant participantFromMap(String oderId, Map<String, dynamic> data) {
    return TestParticipant(
      oderId: oderId,
      userId: data['userId'] ?? '',
      displayName: data['displayName'] ?? '',
      avatarUrl: data['avatarUrl'],
      score: data['score'] ?? 0,
      correctAnswers: data['correctAnswers'] ?? 0,
      totalAnswers: data['totalAnswers'] ?? 0,
      isFinished: data['isFinished'] ?? false,
      joinedAt: _parseTimestamp(data['joinedAt']),
    );
  }

  /// Convert participant to Map
  static Map<String, dynamic> participantToMap(TestParticipant participant) {
    return {
      'userId': participant.userId,
      'displayName': participant.displayName,
      'avatarUrl': participant.avatarUrl,
      'score': participant.score,
      'correctAnswers': participant.correctAnswers,
      'totalAnswers': participant.totalAnswers,
      'isFinished': participant.isFinished,
    };
  }

  static TestRoomStatus _parseStatus(String? status) {
    switch (status) {
      case 'started':
        return TestRoomStatus.started;
      case 'finished':
        return TestRoomStatus.finished;
      default:
        return TestRoomStatus.waiting;
    }
  }

  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }
    return DateTime.now();
  }

  static DateTime? _parseNullableTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }
    return null;
  }
}
