import 'dart:async';
import 'base/base_provider.dart';
import 'base/provider_state.dart';
import '../repositories/match_room_repository.dart';
import '../models/match_room_model.dart';
import '../models/user_model.dart';
import '../models/lesson_model.dart';

/// Provider cho phòng match game
class MatchRoomProvider extends BaseProvider {
  final MatchRoomRepository _repository;

  MatchRoomProvider({MatchRoomRepository? repository})
      : _repository = repository ?? MatchRoomRepository();

  // States
  ProviderState<MatchRoomModel> _roomState = ProviderState.idle();
  ProviderState<MatchRoomModel> get roomState => _roomState;

  List<MatchParticipant> _participants = [];
  List<MatchParticipant> get participants => _participants;

  String? _currentOderId;
  String? get currentOderId => _currentOderId;

  String? _currentUserId;

  // Streams
  StreamSubscription? _roomSubscription;
  StreamSubscription? _participantsSubscription;

  /// Tạo phòng match
  Future<void> createRoom({
    required LessonModel lesson,
    required UserModel host,
    required int cardCount,
    required int gameDuration,
    required int totalCards,
  }) async {
    _roomState = ProviderState.loading();
    _currentUserId = host.uid;
    notifyListeners();

    try {
      final room = await _repository.createRoom(
        lesson: lesson,
        host: host,
        cardCount: cardCount,
        gameDuration: gameDuration,
        totalCards: totalCards,
      );
      _roomState = ProviderState.success(room);
      _subscribeToRoom(room.id);
    } catch (e) {
      _roomState = ProviderState.error(e.toString());
    }
    notifyListeners();
  }

  /// Tham gia phòng
  Future<void> joinRoom({
    required String roomCode,
    required UserModel user,
  }) async {
    _roomState = ProviderState.loading();
    _currentUserId = user.uid;
    notifyListeners();

    try {
      final room = await _repository.joinRoom(
        roomCode: roomCode,
        user: user,
      );
      _roomState = ProviderState.success(room);
      _subscribeToRoom(room.id);
    } catch (e) {
      _roomState = ProviderState.error(e.toString());
    }
    notifyListeners();
  }

  /// Subscribe to room updates
  void _subscribeToRoom(String roomId) {
    _roomSubscription?.cancel();
    _participantsSubscription?.cancel();

    _roomSubscription = _repository.getRoomStream(roomId).listen(
      (room) {
        _roomState = ProviderState.success(room);
        notifyListeners();
      },
      onError: (e) {
        _roomState = ProviderState.error(e.toString());
        notifyListeners();
      },
    );

    _participantsSubscription = _repository.getParticipantsStream(roomId).listen(
      (list) {
        _participants = list;
        // Tự động tìm và set currentOderId dựa trên userId
        if (_currentOderId == null && _currentUserId != null) {
          final myParticipant = list.where((p) => p.userId == _currentUserId).firstOrNull;
          if (myParticipant != null) {
            _currentOderId = myParticipant.oderId;
          }
        }
        notifyListeners();
      },
    );
  }

  /// Bắt đầu game (chỉ host)
  Future<void> startGame() async {
    if (_roomState.data == null) return;
    try {
      await _repository.startGame(_roomState.data!.id);
    } catch (e) {
      _roomState = ProviderState.error(e.toString());
      notifyListeners();
    }
  }

  /// Kết thúc game
  Future<void> finishGame() async {
    if (_roomState.data == null) return;
    try {
      await _repository.finishGame(_roomState.data!.id);
    } catch (e) {
      _roomState = ProviderState.error(e.toString());
      notifyListeners();
    }
  }

  /// Cập nhật điểm
  Future<void> updateScore({
    required int score,
    required int matchedPairs,
    required bool isFinished,
  }) async {
    if (_roomState.data == null || _currentOderId == null) return;
    try {
      await _repository.updateScore(
        roomId: _roomState.data!.id,
        oderId: _currentOderId!,
        score: score,
        matchedPairs: matchedPairs,
        isFinished: isFinished,
      );
    } catch (e) {
      // Silent fail for score updates
    }
  }

  /// Set current participant order ID
  void setCurrentOderId(String oderId) {
    _currentOderId = oderId;
  }

  /// Rời phòng
  Future<void> leaveRoom() async {
    if (_roomState.data == null || _currentOderId == null) return;
    try {
      await _repository.leaveRoom(_roomState.data!.id, _currentOderId!);
    } catch (e) {
      // Silent fail
    }
    clearState();
  }

  /// Xóa phòng (chỉ host)
  Future<void> deleteRoom() async {
    if (_roomState.data == null) return;
    try {
      await _repository.deleteRoom(_roomState.data!.id);
    } catch (e) {
      // Silent fail
    }
    clearState();
  }

  @override
  void clearState() {
    _roomSubscription?.cancel();
    _participantsSubscription?.cancel();
    _roomState = ProviderState.idle();
    _participants = [];
    _currentOderId = null;
    _currentUserId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _roomSubscription?.cancel();
    _participantsSubscription?.cancel();
    super.dispose();
  }
}
