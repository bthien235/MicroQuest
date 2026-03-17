import 'enums/user_role.dart';

class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String? avatarUrl; // Nullable avatar URL
  final int level; // Cấp độ hiện tại
  final int xp; // Tổng kinh nghiệm (dùng cho BXH)
  final int streak; // Current streak
  final int longestStreak; // Longest streak
  final DateTime lastActiveDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, DateTime> achievements;
  final List<String> savedLessons; // Lesson IDs saved by user
  final UserRole role; // Vai trò của user (user/admin)

  UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.avatarUrl,
    required this.level,
    required this.xp,
    required this.streak,
    required this.longestStreak,
    required this.lastActiveDate,
    required this.createdAt,
    required this.updatedAt,
    required this.achievements,
    this.savedLessons = const [],
    this.role = UserRole.user, // Mặc định là user
  });

  // Create a copy with updated fields
  UserModel copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? avatarUrl,
    int? level,
    int? xp,
    int? streak,
    int? longestStreak,
    DateTime? lastActiveDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, DateTime>? achievements,
    List<String>? savedLessons,
    UserRole? role,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      achievements: achievements ?? this.achievements,
      savedLessons: savedLessons ?? this.savedLessons,
      role: role ?? this.role,
    );
  }

  /// Kiểm tra xem user có phải admin không
  bool get isAdmin => role.isAdmin;

  /// Kiểm tra xem user có phải user thông thường không
  bool get isUser => role.isUser;

  @override
  String toString() {
    return 'UserModel(uid: $uid, displayName: $displayName, email: $email, level: $level, xp: $xp, streak: $streak, role: ${role.value})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.uid == uid &&
        other.displayName == displayName &&
        other.email == email &&
        other.avatarUrl == avatarUrl &&
        other.level == level &&
        other.xp == xp &&
        other.streak == streak &&
        other.longestStreak == longestStreak &&
        other.lastActiveDate == lastActiveDate &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return uid.hashCode ^
        displayName.hashCode ^
        email.hashCode ^
        avatarUrl.hashCode ^
        level.hashCode ^
        xp.hashCode ^
        streak.hashCode ^
        longestStreak.hashCode ^
        lastActiveDate.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}
