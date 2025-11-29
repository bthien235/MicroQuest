import 'package:cloud_firestore/cloud_firestore.dart';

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
