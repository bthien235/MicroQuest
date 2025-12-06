/// Trạng thái phòng match
enum MatchRoomStatus {
  waiting,  // Đang chờ người chơi
  started,  // Đã bắt đầu
  finished, // Đã kết thúc
}

/// Model cho phòng match game
class MatchRoomModel {
  final String id;
  final String lessonId;
  final String lessonTitle;
  final String hostId;
  final String hostName;
  final String roomCode;
  final int cardCount;       // Số cặp thẻ
  final int gameDuration;    // Thời gian chơi (giây)
  final MatchRoomStatus status;
  final List<MatchParticipant> participants;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  MatchRoomModel({
    required this.id,
    required this.lessonId,
    required this.lessonTitle,
    required this.hostId,
    required this.hostName,
    required this.roomCode,
    required this.cardCount,
    required this.gameDuration,
    required this.status,
    required this.participants,
    required this.createdAt,
    this.startedAt,
    this.finishedAt,
  });

  MatchRoomModel copyWith({
    String? id,
    String? lessonId,
    String? lessonTitle,
    String? hostId,
    String? hostName,
    String? roomCode,
    int? cardCount,
    int? gameDuration,
    MatchRoomStatus? status,
    List<MatchParticipant>? participants,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? finishedAt,
  }) {
    return MatchRoomModel(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      roomCode: roomCode ?? this.roomCode,
      cardCount: cardCount ?? this.cardCount,
      gameDuration: gameDuration ?? this.gameDuration,
      status: status ?? this.status,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  bool get isHost => hostId.isNotEmpty;
  bool get isWaiting => status == MatchRoomStatus.waiting;
  bool get isStarted => status == MatchRoomStatus.started;
  bool get isFinished => status == MatchRoomStatus.finished;
}

/// Model cho người tham gia match game
class MatchParticipant {
  final String oderId;
  final String oderId2;
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final int score;
  final int matchedPairs;
  final bool isFinished;
  final DateTime joinedAt;

  MatchParticipant({
    required this.oderId,
    this.oderId2 = '',
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    this.score = 0,
    this.matchedPairs = 0,
    this.isFinished = false,
    required this.joinedAt,
  });

  MatchParticipant copyWith({
    String? oderId,
    String? oderId2,
    String? userId,
    String? displayName,
    String? avatarUrl,
    int? score,
    int? matchedPairs,
    bool? isFinished,
    DateTime? joinedAt,
  }) {
    return MatchParticipant(
      oderId: oderId ?? this.oderId,
      oderId2: oderId2 ?? this.oderId2,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      score: score ?? this.score,
      matchedPairs: matchedPairs ?? this.matchedPairs,
      isFinished: isFinished ?? this.isFinished,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

/// Model cho thẻ trong game match
class MatchCard {
  final String id;
  final String cardId;      // ID của CardModel gốc
  final String content;     // Nội dung hiển thị (front hoặc back)
  final bool isFront;       // true = front, false = back
  final bool isMatched;     // Đã được ghép chưa
  final bool isSelected;    // Đang được chọn

  MatchCard({
    required this.id,
    required this.cardId,
    required this.content,
    required this.isFront,
    this.isMatched = false,
    this.isSelected = false,
  });

  MatchCard copyWith({
    String? id,
    String? cardId,
    String? content,
    bool? isFront,
    bool? isMatched,
    bool? isSelected,
  }) {
    return MatchCard(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      content: content ?? this.content,
      isFront: isFront ?? this.isFront,
      isMatched: isMatched ?? this.isMatched,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
