/// Trạng thái phòng test
enum TestRoomStatus {
  waiting,  // Đang chờ người chơi
  started,  // Đã bắt đầu
  finished, // Đã kết thúc
}

/// Model cho phòng test
class TestRoomModel {
  final String id;
  final String lessonId;
  final String lessonTitle;
  final String hostId;
  final String hostName;
  final String roomCode;
  final int questionCount;
  final int timePerQuestion; // Giây
  final TestRoomStatus status;
  final List<TestParticipant> participants;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  TestRoomModel({
    required this.id,
    required this.lessonId,
    required this.lessonTitle,
    required this.hostId,
    required this.hostName,
    required this.roomCode,
    required this.questionCount,
    required this.timePerQuestion,
    required this.status,
    required this.participants,
    required this.createdAt,
    this.startedAt,
    this.finishedAt,
  });

  TestRoomModel copyWith({
    String? id,
    String? lessonId,
    String? lessonTitle,
    String? hostId,
    String? hostName,
    String? roomCode,
    int? questionCount,
    int? timePerQuestion,
    TestRoomStatus? status,
    List<TestParticipant>? participants,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? finishedAt,
  }) {
    return TestRoomModel(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      roomCode: roomCode ?? this.roomCode,
      questionCount: questionCount ?? this.questionCount,
      timePerQuestion: timePerQuestion ?? this.timePerQuestion,
      status: status ?? this.status,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  bool get isHost => hostId.isNotEmpty;
  bool get isWaiting => status == TestRoomStatus.waiting;
  bool get isStarted => status == TestRoomStatus.started;
  bool get isFinished => status == TestRoomStatus.finished;
}

/// Model cho người tham gia test
class TestParticipant {
  final String oderId;
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final int score;
  final int correctAnswers;
  final int totalAnswers;
  final bool isFinished;
  final DateTime joinedAt;

  TestParticipant({
    required this.oderId,
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    this.score = 0,
    this.correctAnswers = 0,
    this.totalAnswers = 0,
    this.isFinished = false,
    required this.joinedAt,
  });

  TestParticipant copyWith({
    String? oderId,
    String? oderId2,
    String? userId,
    String? displayName,
    String? avatarUrl,
    int? score,
    int? correctAnswers,
    int? totalAnswers,
    bool? isFinished,
    DateTime? joinedAt,
  }) {
    return TestParticipant(
      oderId: oderId ?? this.oderId,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      score: score ?? this.score,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      totalAnswers: totalAnswers ?? this.totalAnswers,
      isFinished: isFinished ?? this.isFinished,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
