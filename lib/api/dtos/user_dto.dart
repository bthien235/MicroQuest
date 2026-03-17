import 'package:cloud_firestore/cloud_firestore.dart';

/// Data Transfer Object for current learning progress
/// Lưu tiến độ học tập hiện tại để hiển thị trên HomeScreen
class CurrentLearningProgressDto {
  final String lessonId;
  final String lessonTitle;
  final String mode;
  final int currentIndex;
  final int totalCards;
  final String? classId; // ID của lớp học chứa lesson
  final DateTime startedAt;
  final DateTime updatedAt;

  CurrentLearningProgressDto({
    required this.lessonId,
    required this.lessonTitle,
    required this.mode,
    required this.currentIndex,
    required this.totalCards,
    this.classId,
    required this.startedAt,
    required this.updatedAt,
  });

  /// Create DTO from Firestore map data
  factory CurrentLearningProgressDto.fromMap(Map<String, dynamic> data) {
    return CurrentLearningProgressDto(
      lessonId: data['lessonId'] as String? ?? '',
      lessonTitle: data['lessonTitle'] as String? ?? '',
      mode: data['mode'] as String? ?? 'flashcard',
      currentIndex: data['currentIndex'] as int? ?? 0,
      totalCards: data['totalCards'] as int? ?? 0,
      classId: data['classId'] as String?,
      startedAt: (data['startedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to map for Firestore
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'lessonId': lessonId,
      'lessonTitle': lessonTitle,
      'mode': mode,
      'currentIndex': currentIndex,
      'totalCards': totalCards,
      'startedAt': Timestamp.fromDate(startedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
    if (classId != null) {
      map['classId'] = classId;
    }
    return map;
  }

  /// Check if DTO is valid (has required data)
  bool get isValid => lessonId.isNotEmpty && totalCards > 0;

  @override
  String toString() {
    return 'CurrentLearningProgressDto(lessonId: $lessonId, classId: $classId, mode: $mode, progress: $currentIndex/$totalCards)';
  }
}

/// Data Transfer Object for user progress data from Firestore
/// Isolates Firebase types from business logic
class UserProgressDto {
  final String lessonId;
  final Map<String, dynamic> data;

  UserProgressDto({required this.lessonId, required this.data});

  /// Create DTO from Firestore DocumentSnapshot
  factory UserProgressDto.fromFirestore(DocumentSnapshot doc) {
    return UserProgressDto(
      lessonId: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  /// Create DTO from QueryDocumentSnapshot
  factory UserProgressDto.fromQueryDoc(QueryDocumentSnapshot doc) {
    return UserProgressDto(
      lessonId: doc.id,
      data: doc.data() as Map<String, dynamic>? ?? {},
    );
  }

  @override
  String toString() {
    return 'UserProgressDto(lessonId: $lessonId)';
  }
}

/// Data Transfer Object for a list of user progress records
class UserProgressListDto {
  final List<UserProgressDto> progressList;

  UserProgressListDto({required this.progressList});

  /// Create DTO from Firestore QuerySnapshot
  factory UserProgressListDto.fromQuerySnapshot(QuerySnapshot snapshot) {
    final progressList = snapshot.docs
        .map((doc) => UserProgressDto.fromQueryDoc(doc))
        .toList();

    return UserProgressListDto(progressList: progressList);
  }

  /// Get the count of progress records
  int get count => progressList.length;

  @override
  String toString() {
    return 'UserProgressListDto(count: $count)';
  }
}

/// Data Transfer Object for user achievements data
class UserAchievementsDto {
  final Map<String, dynamic> achievements;

  UserAchievementsDto({required this.achievements});

  /// Create DTO from raw achievements map
  factory UserAchievementsDto.fromMap(Map<String, dynamic> achievements) {
    return UserAchievementsDto(achievements: achievements);
  }

  /// Check if user has a specific achievement
  bool hasAchievement(String achievementId) {
    return achievements.containsKey(achievementId);
  }

  /// Get the count of achievements
  int get count => achievements.length;

  @override
  String toString() {
    return 'UserAchievementsDto(count: $count)';
  }
}
