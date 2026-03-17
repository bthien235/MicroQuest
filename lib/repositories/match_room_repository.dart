import '../api/match_room_api.dart';
import '../api/code_generator_api.dart';
import '../api/dtos/match_room_dto.dart';
import '../models/match_room_model.dart';
import '../models/user_model.dart';
import '../models/lesson_model.dart';
import '../core/errors/error_handler.dart';
import 'mappers/match_room_mapper.dart';
import 'validators/match_room_validator.dart';

/// Repository cho phòng match - xử lý business logic
class MatchRoomRepository {
  final MatchRoomApi _api;
  final CodeGeneratorApi _codeGeneratorApi;

  MatchRoomRepository({MatchRoomApi? api, CodeGeneratorApi? codeGeneratorApi})
      : _api = api ?? MatchRoomApi(),
        _codeGeneratorApi = codeGeneratorApi ?? CodeGeneratorApi();

  /// Tạo phòng match mới
  Future<MatchRoomModel> createRoom({
    required LessonModel lesson,
    required UserModel host,
    required int cardCount,
    required int gameDuration,
    required int totalCards,
  }) async {
    try {
      // Validate
      MatchRoomValidator.validateMinCards(totalCards);
      MatchRoomValidator.validateGameConfig(
        cardCount: cardCount,
        gameDuration: gameDuration,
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
        'cardCount': cardCount,
        'gameDuration': gameDuration,
        'status': 'waiting',
      };

      final roomId = await _api.createRoom(roomData);

      // Add host as participant
      final participantData = {
        'userId': host.uid,
        'displayName': host.displayName,
        'avatarUrl': host.avatarUrl,
        'score': 0,
        'matchedPairs': 0,
        'isFinished': false,
      };
      await _api.addParticipant(roomId, participantData);

      // Get created room
      final dto = await _api.getRoomById(roomId);
      return MatchRoomMapper.fromDto(dto);
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Tham gia phòng bằng mã code
  Future<MatchRoomModel> joinRoom({
    required String roomCode,
    required UserModel user,
  }) async {
    try {
      MatchRoomValidator.validateRoomCode(roomCode);

      final dto = await _api.getRoomByCode(roomCode);
      if (dto == null) {
        throw Exception('Không tìm thấy phòng với mã này');
      }

      final room = MatchRoomMapper.fromDto(dto);
      if (!room.isWaiting) {
        throw Exception('Phòng đã bắt đầu hoặc kết thúc');
      }

      // Add participant
      final participantData = {
        'userId': user.uid,
        'displayName': user.displayName,
        'avatarUrl': user.avatarUrl,
        'score': 0,
        'matchedPairs': 0,
        'isFinished': false,
      };
      await _api.addParticipant(room.id, participantData);

      return room;
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Bắt đầu game
  Future<void> startGame(String roomId) async {
    try {
      await _api.updateRoomStatus(roomId, 'started');
    } catch (e) {
      throw Exception(ErrorHandler.handleGenericError(e));
    }
  }

  /// Kết thúc game
  Future<void> finishGame(String roomId) async {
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
    required int matchedPairs,
    required bool isFinished,
  }) async {
    try {
      await _api.updateParticipantScore(roomId, oderId, {
        'score': score,
        'matchedPairs': matchedPairs,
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

  /// Stream phòng match
  Stream<MatchRoomModel> getRoomStream(String roomId) {
    return _api.getRoomStream(roomId).map((snapshot) {
      final data = snapshot.data() as Map<String, dynamic>? ?? {};
      return MatchRoomMapper.fromDto(
        MatchRoomDataDto(id: snapshot.id, data: data),
      );
    });
  }

  /// Stream participants
  Stream<List<MatchParticipant>> getParticipantsStream(String roomId) {
    return _api.getParticipantsStream(roomId).map((snapshot) {
      return snapshot.docs.map((doc) {
        return MatchRoomMapper.participantFromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }
}
