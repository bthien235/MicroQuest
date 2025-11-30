import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dtos/auth_dto.dart';
import 'dtos/user_dto.dart';

/// API layer for User operations with Firestore
/// Returns DTOs instead of Firebase types to isolate Firebase SDK
class UserApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get user data by UID
  /// Returns UserDataDto instead of DocumentSnapshot
  Future<UserDataDto> getUserById(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return UserDataDto.fromFirestore(doc);
  }

  /// Get current user data
  /// Returns UserDataDto instead of DocumentSnapshot
  Future<UserDataDto> getCurrentUserData() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No current user found');
    }
    final doc = await _firestore.collection('users').doc(currentUser.uid).get();
    return UserDataDto.fromFirestore(doc);
  }

  /// Update user profile
  Future<void> updateUserProfile(
    String uid,
    Map<String, dynamic> userData,
  ) async {
    await _firestore.collection('users').doc(uid).update({
      ...userData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update user XP and level
  Future<void> updateUserXP(String uid, int xpToAdd) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) {
      throw Exception('User not found');
    }

    final currentXP = userDoc.get('totalXP') ?? 0;
    final newXP = currentXP + xpToAdd;
    final newLevel = _calculateLevel(newXP);

    await _firestore.collection('users').doc(uid).update({
      'totalXP': newXP,
      'level': newLevel,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update user streak
  Future<void> updateUserStreak(String uid) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) {
      throw Exception('User not found');
    }

    final now = DateTime.now();
    final lastActive = (userDoc.get('lastActiveDate') as Timestamp?)?.toDate();
    final currentStreak = userDoc.get('currentStreak') ?? 0;
    final longestStreak = userDoc.get('longestStreak') ?? 0;

    int newStreak = currentStreak;
    int newLongestStreak = longestStreak;

    if (lastActive == null) {
      // First time activity
      newStreak = 1;
    } else {
      final daysDifference = now.difference(lastActive).inDays;

      if (daysDifference == 0) {
        // Same day, no change
        return;
      } else if (daysDifference == 1) {
        // Consecutive day
        newStreak = currentStreak + 1;
      } else {
        // Streak broken
        newStreak = 1;
      }
    }

    if (newStreak > newLongestStreak) {
      newLongestStreak = newStreak;
    }

    await _firestore.collection('users').doc(uid).update({
      'currentStreak': newStreak,
      'longestStreak': newLongestStreak,
      'lastActiveDate': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Add achievement to user
  Future<void> addAchievement(String uid, String achievementId) async {
    await _firestore.collection('users').doc(uid).update({
      'achievements.$achievementId': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get user achievements
  /// Returns UserAchievementsDto instead of raw Map
  Future<UserAchievementsDto> getUserAchievements(String uid) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) {
      throw Exception('User not found');
    }
    final achievements =
        userDoc.get('achievements') as Map<String, dynamic>? ?? {};
    return UserAchievementsDto.fromMap(achievements);
  }

  /// Get user progress for a lesson
  /// Returns UserProgressDto instead of DocumentSnapshot
  Future<UserProgressDto> getUserProgress(String uid, String lessonId) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('progress')
        .doc(lessonId)
        .get();
    return UserProgressDto.fromFirestore(doc);
  }

  /// Update user progress for a lesson
  Future<void> updateUserProgress(
    String uid,
    String lessonId,
    Map<String, dynamic> progressData,
  ) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('progress')
        .doc(lessonId)
        .set({
          ...progressData,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  /// Get all user progress
  /// Returns UserProgressListDto instead of QuerySnapshot
  Future<UserProgressListDto> getAllUserProgress(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('progress')
        .get();
    return UserProgressListDto.fromQuerySnapshot(snapshot);
  }

  /// Get multiple users by IDs
  /// Returns list of UserDataDto
  Future<List<UserDataDto>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) {
      return [];
    }

    // Firestore 'in' query has a limit of 10 items
    // Split into chunks if needed
    final List<UserDataDto> allUsers = [];
    
    for (int i = 0; i < userIds.length; i += 10) {
      final chunk = userIds.skip(i).take(10).toList();
      final snapshot = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      
      allUsers.addAll(
        snapshot.docs.map((doc) => UserDataDto.fromFirestore(doc)).toList(),
      );
    }

    return allUsers;
  }

  /// Search users by display name
  /// Returns list of UserDataDto instead of QuerySnapshot
  Future<List<UserDataDto>> searchUsers(String searchTerm) async {
    final snapshot = await _firestore
        .collection('users')
        .where('displayName', isGreaterThanOrEqualTo: searchTerm)
        .where('displayName', isLessThanOrEqualTo: '$searchTerm\uf8ff')
        .limit(10)
        .get();

    return snapshot.docs.map((doc) => UserDataDto.fromFirestore(doc)).toList();
  }

  /// Get user stream for real-time updates
  /// Note: Still returns Stream<DocumentSnapshot> for real-time functionality
  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  /// Add lesson to user's saved lessons
  Future<void> addSavedLesson(String uid, String lessonId) async {
    // Sử dụng set với merge: true để tự động tạo field nếu chưa có
    await _firestore.collection('users').doc(uid).set({
      'savedLessons': FieldValue.arrayUnion([lessonId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Remove lesson from user's saved lessons
  Future<void> removeSavedLesson(String uid, String lessonId) async {
    // Sử dụng set với merge: true để tránh lỗi nếu field không tồn tại
    await _firestore.collection('users').doc(uid).set({
      'savedLessons': FieldValue.arrayRemove([lessonId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Get user's saved lesson IDs
  Future<List<String>> getSavedLessonIds(String uid) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) {
      throw Exception('User not found');
    }

    // Sử dụng data() để tránh exception khi field không tồn tại
    final data = userDoc.data();
    if (data == null) {
      return [];
    }

    final savedLessons = data['savedLessons'] as List<dynamic>?;
    return savedLessons?.cast<String>() ?? [];
  }

  /// Get all users (Admin only)
  Future<List<UserDataDto>> getAllUsers() async {
    final snapshot = await _firestore.collection('users').get();
    return snapshot.docs.map((doc) => UserDataDto.fromFirestore(doc)).toList();
  }

  /// Update user role (Admin only)
  Future<void> updateUserRole(String uid, String role) async {
    await _firestore.collection('users').doc(uid).update({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Calculate level based on XP
  /// Private helper method
  int _calculateLevel(int xp) {
    // Simple level calculation: each level requires 100 XP more than the previous
    // Level 1: 0-99 XP, Level 2: 100-299 XP, Level 3: 300-599 XP, etc.
    int level = 1;
    int xpRequired = 100;
    int totalXPRequired = 0;

    while (xp >= totalXPRequired + xpRequired) {
      totalXPRequired += xpRequired;
      level++;
      xpRequired += 100;
    }

    return level;
  }
}
