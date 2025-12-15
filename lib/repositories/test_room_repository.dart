import '../api/test_room_api.dart';
import '../api/code_generator_api.dart';
import '../api/dtos/test_room_dto.dart';
import '../models/test_room_model.dart';
import '../models/user_model.dart';
import '../models/lesson_model.dart';
import '../core/errors/error_handler.dart';
import 'mappers/test_room_mapper.dart';
import 'validators/test_room_validator.dart';

/// Repository cho phòng test - xử lý business logic
class TestRoomRepository {
  final TestRoomApi _api;
  final CodeGeneratorApi _codeGeneratorApi;

  TestRoomRepository({TestRoomApi? api, CodeGeneratorApi? codeGeneratorApi})
      : _api = api ?? TestRoomApi(),
        _codeGeneratorApi = codeGeneratorApi ?? CodeGeneratorApi();

  /// Tạo phòng test mới
  Future<TestRoomModel> createRoom({
    required LessonModel lesson,
    required UserModel host,
    required int questionCount,
    required int timePerQuestion,
    required int totalCards,
  }) async {
    try {
      // Validate
      TestRoomValidator.validateMinCards(totalCards);
      TestRoomValidator.validateTestConfig(
        questionCount: questionCount,
        timePerQuestion: timePerQuestion,
        totalCards: totalCards,
      );

      // Generate room code - sử dụng CodeGeneratorApi để đảm bảo unique
      final uniqueCode = await _codeGeneratorApi.generateUniqueCode();
      final roomCode = await _api.generateRoomCode(uniqueCode: uniqueCode);

      // Create room data
      final roomData = {
        'lessonId': lesson.id,
        'lessonTitle': lesson.title,
        'hostId': host.uid,
        'hostName': host.displayName,
        'roomCode': roomCode,
        'questionCount': questionCount,
        'timePerQuestion': timePerQuestion,
        'status': 'waiting',
      };

      final roomId = await _api.createRoom(roomData);

      // Add host as participant
      final participantData = {
        'userId': host.uid,
        'displayName': host.displayName,
        'avatarUrl': host.avatarUrl,
        'score': 0,
        'correctAnswers': 0,
        'totalAnswers': 0,
        'isFinished': false,
      };
      await _api.addParticipant(roomId, participantData);

      // Get created room
      final dto = await _api.getRoomById(roomId);
      return TestRoomMapper.fromDto(dto);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Tham gia phòng bằng mã code
  Future<TestRoomModel> joinRoom({
    required String roomCode,
    required UserModel user,
  }) async {
    try {
      TestRoomValidator.validateRoomCode(roomCode);

      final dto = await _api.getRoomByCode(roomCode);
      if (dto == null) {
        throw Exception('Không tìm thấy phòng với mã này');
      }

      final room = TestRoomMapper.fromDto(dto);
      if (!room.isWaiting) {
        throw Exception('Phòng đã bắt đầu hoặc kết thúc');
      }

      // Add participant
      final participantData = {
        'userId': user.uid,
        'displayName': user.displayName,
        'avatarUrl': user.avatarUrl,
        'score': 0,
        'correctAnswers': 0,
        'totalAnswers': 0,
        'isFinished': false,
      };
      await _api.addParticipant(room.id, participantData);

      return room;
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Bắt đầu test
  Future<void> startTest(String roomId) async {
    try {
      await _api.updateRoomStatus(roomId, 'started');
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Kết thúc test
  Future<void> finishTest(String roomId) async {
    try {
      await _api.updateRoomStatus(roomId, 'finished');
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Cập nhật điểm
  Future<void> updateScore({
    required String roomId,
    required String oderId,
    required int score,
    required int correctAnswers,
    required int totalAnswers,
    required bool isFinished,
  }) async {
    try {
      await _api.updateParticipantScore(roomId, oderId, {
        'score': score,
        'correctAnswers': correctAnswers,
        'totalAnswers': totalAnswers,
        'isFinished': isFinished,
      });
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Rời phòng
  Future<void> leaveRoom(String roomId, String oderId) async {
    try {
      await _api.leaveRoom(roomId, oderId);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Xóa phòng
  Future<void> deleteRoom(String roomId) async {
    try {
      await _api.deleteRoom(roomId);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Stream phòng test
  Stream<TestRoomModel> getRoomStream(String roomId) {
    return _api.getRoomStream(roomId).map((snapshot) {
      final data = snapshot.data() as Map<String, dynamic>? ?? {};
      return TestRoomMapper.fromDto(
        TestRoomDataDto(id: snapshot.id, data: data),
      );
    });
  }

  /// Stream participants
  Stream<List<TestParticipant>> getParticipantsStream(String roomId) {
    return _api.getParticipantsStream(roomId).map((snapshot) {
      return snapshot.docs.map((doc) {
        return TestRoomMapper.participantFromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }
}
