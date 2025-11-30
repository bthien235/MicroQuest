class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String photoURL;
  final int totalXP;
  final int level;
  final int currentStreak;
  final int longestStreak;
  final DateTime lastActiveDate;
  final DateTime createdAt;
  final Map<String, DateTime> achievements;
  final List<String> savedLessons; // Lesson IDs saved by user

  UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.photoURL,
    required this.totalXP,
    required this.level,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastActiveDate,
    required this.createdAt,
    required this.achievements,
    this.savedLessons = const [],
  });

  // Create a copy with updated fields
  UserModel copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? photoURL,
    int? totalXP,
    int? level,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastActiveDate,
    DateTime? createdAt,
    Map<String, DateTime>? achievements,
    List<String>? savedLessons,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoURL: photoURL ?? this.photoURL,
      totalXP: totalXP ?? this.totalXP,
      level: level ?? this.level,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      createdAt: createdAt ?? this.createdAt,
      achievements: achievements ?? this.achievements,
      savedLessons: savedLessons ?? this.savedLessons,
    );
  }

  @override
  String toString() {
    return 'UserModel(uid: $uid, displayName: $displayName, email: $email, level: $level, totalXP: $totalXP)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.uid == uid &&
        other.displayName == displayName &&
        other.email == email &&
        other.photoURL == photoURL &&
        other.totalXP == totalXP &&
        other.level == level &&
        other.currentStreak == currentStreak &&
        other.longestStreak == longestStreak &&
        other.lastActiveDate == lastActiveDate &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return uid.hashCode ^
        displayName.hashCode ^
        email.hashCode ^
        photoURL.hashCode ^
        totalXP.hashCode ^
        level.hashCode ^
        currentStreak.hashCode ^
        longestStreak.hashCode ^
        lastActiveDate.hashCode ^
        createdAt.hashCode;
  }
}
