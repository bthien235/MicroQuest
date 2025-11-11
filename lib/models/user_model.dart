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
  });
}
