import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/learning_activity_model.dart';

/// API cho learning activity (subcollection của user)
/// Path: users/{uid}/learningActivity/{dateId}
class LearningActivityApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lấy activity của ngày hôm nay
  Future<LearningActivityModel?> getTodayActivity(String uid) async {
    final dateId = LearningActivityModel.createDateId(DateTime.now());
    return getActivityByDate(uid, dateId);
  }

  /// Lấy activity theo ngày
  Future<LearningActivityModel?> getActivityByDate(
    String uid,
    String dateId,
  ) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('learningActivity')
          .doc(dateId)
          .get();

      if (!doc.exists) return null;
      return LearningActivityModel.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  /// Tăng số lần hoàn thành cho một mode
  /// Trả về activity đã cập nhật
  Future<LearningActivityModel> incrementModeCompletion(
    String uid,
    String modeString,
  ) async {
    final dateId = LearningActivityModel.createDateId(DateTime.now());
    final docRef = _firestore
        .collection('users')
        .doc(uid)
        .collection('learningActivity')
        .doc(dateId);

    final doc = await docRef.get();
    final now = DateTime.now();

    if (!doc.exists) {
      // Tạo mới
      final newActivity = LearningActivityModel(
        odateId: dateId,
        modeCompletions: {modeString: 1},
        totalCompletions: 1,
        streakUpdatedToday: false,
        createdAt: now,
        updatedAt: now,
      );
      await docRef.set(newActivity.toFirestore());
      return newActivity;
    } else {
      // Cập nhật
      final currentActivity = LearningActivityModel.fromFirestore(doc);
      final newModeCount =
          (currentActivity.modeCompletions[modeString] ?? 0) + 1;
      final newModeCompletions = Map<String, int>.from(
        currentActivity.modeCompletions,
      );
      newModeCompletions[modeString] = newModeCount;

      await docRef.update({
        'modeCompletions.$modeString': newModeCount,
        'totalCompletions': FieldValue.increment(1),
        'updatedAt': Timestamp.fromDate(now),
      });

      return currentActivity.copyWith(
        modeCompletions: newModeCompletions,
        totalCompletions: currentActivity.totalCompletions + 1,
        updatedAt: now,
      );
    }
  }

  /// Đánh dấu đã cập nhật streak hôm nay
  Future<void> markStreakUpdatedToday(String uid) async {
    final dateId = LearningActivityModel.createDateId(DateTime.now());
    final docRef = _firestore
        .collection('users')
        .doc(uid)
        .collection('learningActivity')
        .doc(dateId);

    final doc = await docRef.get();
    final now = DateTime.now();

    if (!doc.exists) {
      // Tạo mới với streakUpdatedToday = true
      final newActivity = LearningActivityModel(
        odateId: dateId,
        modeCompletions: {},
        totalCompletions: 0,
        streakUpdatedToday: true,
        createdAt: now,
        updatedAt: now,
      );
      await docRef.set(newActivity.toFirestore());
    } else {
      await docRef.update({
        'streakUpdatedToday': true,
        'updatedAt': Timestamp.fromDate(now),
      });
    }
  }

  /// Kiểm tra đã cập nhật streak hôm nay chưa
  Future<bool> hasUpdatedStreakToday(String uid) async {
    final activity = await getTodayActivity(uid);
    return activity?.streakUpdatedToday ?? false;
  }

  /// Lấy tổng số completions theo mode trong khoảng thời gian
  Future<int> getTotalCompletionsByMode(
    String uid,
    String modeString, {
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    Query query = _firestore
        .collection('users')
        .doc(uid)
        .collection('learningActivity');

    if (fromDate != null) {
      final fromDateId = LearningActivityModel.createDateId(fromDate);
      query = query.where(
        FieldPath.documentId,
        isGreaterThanOrEqualTo: fromDateId,
      );
    }

    if (toDate != null) {
      final toDateId = LearningActivityModel.createDateId(toDate);
      query = query.where(FieldPath.documentId, isLessThanOrEqualTo: toDateId);
    }

    final snapshot = await query.get();
    int total = 0;

    for (final doc in snapshot.docs) {
      final activity = LearningActivityModel.fromFirestore(doc);
      total += activity.getCompletionCountByString(modeString);
    }

    return total;
  }

  /// Lấy dữ liệu streak trong tuần hiện tại (Thứ 2 -> Chủ nhật)
  /// Trả về List<bool> với 7 phần tử tương ứng T2-CN
  Future<List<bool>> getWeeklyStreakData(String uid) async {
    final now = DateTime.now();
    
    // Tính ngày đầu tuần (Thứ 2)
    // weekday: 1 = Monday, 7 = Sunday
    final daysFromMonday = now.weekday - 1;
    final monday = DateTime(now.year, now.month, now.day - daysFromMonday);
    
    // Tạo list cho 7 ngày trong tuần (mặc định false)
    final List<bool> weeklyData = List.filled(7, false);
    
    // Query activities trong tuần
    final mondayId = LearningActivityModel.createDateId(monday);
    final sunday = monday.add(const Duration(days: 6));
    final sundayId = LearningActivityModel.createDateId(sunday);
    
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('learningActivity')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: mondayId)
          .where(FieldPath.documentId, isLessThanOrEqualTo: sundayId)
          .get();
      
      for (final doc in snapshot.docs) {
        final activity = LearningActivityModel.fromFirestore(doc);
        // Chỉ thắp lửa khi streakUpdatedToday = true
        if (activity.streakUpdatedToday) {
          // Parse dateId để tính index (0 = T2, 6 = CN)
          final parts = activity.odateId.split('-');
          if (parts.length == 3) {
            final date = DateTime(
              int.parse(parts[0]),
              int.parse(parts[1]),
              int.parse(parts[2]),
            );
            final dayIndex = date.weekday - 1; // 0-6
            if (dayIndex >= 0 && dayIndex < 7) {
              weeklyData[dayIndex] = true;
            }
          }
        }
      }
    } catch (e) {
      rethrow;
    }
    
    return weeklyData;
  }

  /// Stream lắng nghe realtime activity của ngày hôm nay
  /// Dùng để cập nhật trạng thái lửa khi streakUpdatedToday thay đổi
  Stream<LearningActivityModel?> getTodayActivityStream(String uid) {
    final dateId = LearningActivityModel.createDateId(DateTime.now());
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('learningActivity')
        .doc(dateId)
        .snapshots()
        .map((doc) {
          if (!doc.exists) return null;
          return LearningActivityModel.fromFirestore(doc);
        });
  }

  /// Lấy danh sách các ngày có streak trong tháng hiện tại
  /// Trả về List<DateTime> các ngày đã thắp chuỗi
  Future<List<DateTime>> getMonthlyStreakDates(String uid, {int? year, int? month}) async {
    final now = DateTime.now();
    final targetYear = year ?? now.year;
    final targetMonth = month ?? now.month;
    
    final firstDayOfMonth = DateTime(targetYear, targetMonth, 1);
    final lastDayOfMonth = DateTime(targetYear, targetMonth + 1, 0);
    
    final firstDateId = LearningActivityModel.createDateId(firstDayOfMonth);
    final lastDateId = LearningActivityModel.createDateId(lastDayOfMonth);
    
    final List<DateTime> streakDates = [];
    
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('learningActivity')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: firstDateId)
          .where(FieldPath.documentId, isLessThanOrEqualTo: lastDateId)
          .get();
      
      for (final doc in snapshot.docs) {
        final activity = LearningActivityModel.fromFirestore(doc);
        if (activity.streakUpdatedToday) {
          final parts = activity.odateId.split('-');
          if (parts.length == 3) {
            final date = DateTime(
              int.parse(parts[0]),
              int.parse(parts[1]),
              int.parse(parts[2]),
            );
            streakDates.add(date);
          }
        }
      }
    } catch (e) {
      rethrow;
    }
    
    return streakDates;
  }
}
