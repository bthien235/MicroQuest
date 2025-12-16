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

  /// Update user XP (schema mới chỉ dùng field xp)
  Future<void> updateUserXP(String uid, int xpToAdd) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) {
      throw Exception('User not found');
    }

    // Tương thích ngược: đọc từ xp hoặc totalXP
    final currentXP = (userDoc.get('xp') ?? userDoc.get('totalXP') ?? 0) as int;
    final newXP = currentXP + xpToAdd;

    await _firestore.collection('users').doc(uid).update({
      'xp': newXP,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update user XP and level together
  Future<void> updateUserXPAndLevel(String uid, int newXP, int newLevel) async {
    await _firestore.collection('users').doc(uid).update({
      'xp': newXP,
      'level': newLevel,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update only user level (for syncing)
  Future<void> updateUserLevel(String uid, int newLevel) async {
    await _firestore.collection('users').doc(uid).update({
      'level': newLevel,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update user streak (schema mới dùng field streak thay vì currentStreak)
  Future<void> updateUserStreak(String uid) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) {
      throw Exception('User not found');
    }

    final now = DateTime.now();
    final lastActive = (userDoc.get('lastActiveDate') as Timestamp?)?.toDate();
    
    // Tương thích ngược: đọc từ streak hoặc currentStreak
    final currentStreak = (userDoc.get('streak') ?? userDoc.get('currentStreak') ?? 0) as int;
    final longestStreak = (userDoc.get('longestStreak') ?? 0) as int;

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
      'streak': newStreak,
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
  /// Returns Stream<UserDataDto> for real-time functionality
  Stream<UserDataDto> getUserStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map(
      (doc) => UserDataDto.fromFirestore(doc),
    );
  }

  /// Get lesson completions stream for real-time updates
  Stream<QuerySnapshot> getLessonCompletionsStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('lessonCompletions')
        .snapshots();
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

  /// Get all users stream for real-time leaderboard
  Stream<List<UserDataDto>> getAllUsersStream() {
    return _firestore.collection('users').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => UserDataDto.fromFirestore(doc)).toList(),
    );
  }

  /// Update user role (Admin only)
  Future<void> updateUserRole(String uid, String role) async {
    await _firestore.collection('users').doc(uid).update({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ============ Current Learning Progress ============

  /// Get current learning progress
  Future<CurrentLearningProgressDto?> getCurrentLearningProgress(String uid) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) return null;

    final data = userDoc.data();
    if (data == null) return null;

    final progressData = data['currentLearningProgress'] as Map<String, dynamic>?;
    if (progressData == null) return null;

    return CurrentLearningProgressDto.fromMap(progressData);
  }

  /// Save current learning progress
  Future<void> saveCurrentLearningProgress(
    String uid,
    CurrentLearningProgressDto progress,
  ) async {
    await _firestore.collection('users').doc(uid).set({
      'currentLearningProgress': progress.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Update current learning progress (chỉ cập nhật currentIndex)
  Future<void> updateCurrentLearningProgressIndex(
    String uid,
    int currentIndex,
  ) async {
    await _firestore.collection('users').doc(uid).update({
      'currentLearningProgress.currentIndex': currentIndex,
      'currentLearningProgress.updatedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Clear current learning progress (khi hoàn thành hoặc chuyển lesson khác)
  Future<void> clearCurrentLearningProgress(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'currentLearningProgress': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ============ Lesson Completion ============

  /// Save lesson completion record
  Future<void> saveLessonCompletion(
    String uid,
    String lessonId,
    Map<String, dynamic> completionData,
  ) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('lessonCompletions')
        .doc(lessonId)
        .set({
          ...completionData,
          'completedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  /// Get lesson completion by lessonId
  Future<Map<String, dynamic>?> getLessonCompletion(
    String uid,
    String lessonId,
  ) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('lessonCompletions')
        .doc(lessonId)
        .get();
    
    if (!doc.exists) return null;
    return doc.data();
  }

  /// Get all lesson completions for a user
  Future<QuerySnapshot> getAllLessonCompletions(String uid) async {
    return await _firestore
        .collection('users')
        .doc(uid)
        .collection('lessonCompletions')
        .get();
  }

  /// Get lesson completions by classId
  Future<QuerySnapshot> getLessonCompletionsByClass(
    String uid,
    String classId,
  ) async {
    return await _firestore
        .collection('users')
        .doc(uid)
        .collection('lessonCompletions')
        .where('classId', isEqualTo: classId)
        .get();
  }

  /// Check if lesson is completed (any mode with score >= threshold)
  Future<bool> isLessonCompleted(String uid, String lessonId) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('lessonCompletions')
        .doc(lessonId)
        .get();
    
    if (!doc.exists) return false;
    
    final data = doc.data();
    if (data == null) return false;
    
    final score = data['score'] as int? ?? 0;
    final mode = data['mode'] as String? ?? '';
    
    // Flashcard: hoàn thành = true, Quiz: score >= 100
    if (mode == 'flashcard') {
      return score >= 100;
    } else if (mode == 'learn') {
      return score >= 100;
    }
    return score >= 100;
  }
}
