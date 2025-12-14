import 'package:cloud_firestore/cloud_firestore.dart';
import '../api/learning_activity_api.dart';
import '../api/mission_api.dart';
import '../api/mission_progress_api.dart';
import '../api/user_api.dart';
import '../api/level_api.dart';
import '../core/helpers/level_calculator.dart';
import '../core/helpers/streak_calculator.dart';
import '../models/enums/learning_mode.dart';
import '../models/learning_activity_model.dart';
import '../models/level_config_model.dart';
import '../models/mission_model.dart';
import '../repositories/mappers/mission_mapper.dart';

/// Service xử lý logic tracking learning activity và auto-complete missions
class LearningActivityService {
  final LearningActivityApi _activityApi;
  final MissionApi _missionApi;
  final MissionProgressApi _progressApi;
  final UserApi _userApi;
  final LevelApi _levelApi;

  LearningActivityService({
    LearningActivityApi? activityApi,
    MissionApi? missionApi,
    MissionProgressApi? progressApi,
    UserApi? userApi,
    LevelApi? levelApi,
  }) : _activityApi = activityApi ?? LearningActivityApi(),
       _missionApi = missionApi ?? MissionApi(),
       _progressApi = progressApi ?? MissionProgressApi(),
       _userApi = userApi ?? UserApi(),
       _levelApi = levelApi ?? LevelApi();

  /// Ghi nhận hoàn thành một chế độ học
  /// Tự động check và complete các missions liên quan
  Future<LearningCompletionResult> recordLearningCompletion({
    required String uid,
    required LearningMode mode,
    required List<String> userClassIds,
    String? lessonId,
  }) async {
    try {
      final modeString = mode.toJson();

      // 1. Tăng activity count
      final activity = await _activityApi.incrementModeCompletion(
        uid,
        modeString,
      );

      // 2. Lấy tất cả missions active liên quan đến mode này
      final missions = await _getRelevantMissions(
        uid: uid,
        modeString: modeString,
        userClassIds: userClassIds,
        lessonId: lessonId,
      );

      // 3. Check và complete các missions đủ điều kiện
      int totalXpEarned = 0;
      bool streakUpdated = false;
      final completedMissions = <MissionModel>[];

      for (final mission in missions) {
        final result = await _checkAndCompleteMission(
          uid: uid,
          mission: mission,
          activity: activity,
        );

        if (result.completed) {
          totalXpEarned += result.xpEarned;
          completedMissions.add(mission);

          // Check streak (chỉ 1 lần/ngày)
          if (mission.streakEligible && !streakUpdated) {
            final hasUpdated = await _activityApi.hasUpdatedStreakToday(uid);
            if (!hasUpdated) {
              await _updateStreak(uid);
              await _activityApi.markStreakUpdatedToday(uid);
              streakUpdated = true;
            }
          }
        }
      }

      return LearningCompletionResult(
        activity: activity,
        completedMissions: completedMissions,
        totalXpEarned: totalXpEarned,
        streakUpdated: streakUpdated,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Lấy các missions liên quan đến mode
  Future<List<MissionModel>> _getRelevantMissions({
    required String uid,
    required String modeString,
    required List<String> userClassIds,
    String? lessonId,
  }) async {
    final List<MissionModel> result = [];

    // Lấy global missions
    final globalDtos = await _missionApi.getGlobalMissions();
    for (final dto in globalDtos) {
      if (dto.requirementType == modeString) {
        result.add(MissionMapper.toModel(dto));
      }
    }

    // Lấy class missions
    if (userClassIds.isNotEmpty) {
      final classDtos = await _missionApi.getClassMissions(userClassIds);
      for (final dto in classDtos) {
        if (dto.requirementType == modeString) {
          result.add(MissionMapper.toModel(dto));
        }
      }
    }

    // Lấy lesson missions
    if (lessonId != null) {
      final lessonDtos = await _missionApi.getLessonMissions([lessonId]);
      for (final dto in lessonDtos) {
        if (dto.requirementType == modeString) {
          result.add(MissionMapper.toModel(dto));
        }
      }
    }

    return result;
  }

  /// Check và complete mission nếu đủ điều kiện
  Future<_MissionCheckResult> _checkAndCompleteMission({
    required String uid,
    required MissionModel mission,
    required LearningActivityModel activity,
  }) async {
    // Lấy progress hiện tại
    final progress = await _progressApi.getProgress(uid, mission.id);

    // Kiểm tra one_time đã hoàn thành chưa
    if (mission.type == MissionType.oneTime &&
        progress?.status == 'completed') {
      return _MissionCheckResult(completed: false, xpEarned: 0);
    }

    // Kiểm tra daily đã hoàn thành hôm nay chưa
    if (mission.type == MissionType.daily && progress != null) {
      final lastCompleted = progress.lastCompletedAt;
      if (lastCompleted != null && _isSameDay(lastCompleted, DateTime.now())) {
        return _MissionCheckResult(completed: false, xpEarned: 0);
      }
    }

    // Lấy số lần hoàn thành theo requirement type
    final completionCount = activity.getCompletionCountByString(
      mission.requirementType,
    );

    // Xử lý theo loại mission
    switch (mission.type) {
      case MissionType.oneTime:
      case MissionType.daily:
        // Check đủ requirement value chưa
        if (completionCount >= mission.requirementValue) {
          await _completeMission(uid, mission);
          return _MissionCheckResult(
            completed: true,
            xpEarned: mission.xpReward,
          );
        }
        break;

      case MissionType.event:
        // Event mission: check từng milestone
        final nextMilestone = _getNextEventMilestone(
          progress?.timesCompleted ?? 0,
          mission.requirementValue,
        );

        if (completionCount >= nextMilestone) {
          await _completeMission(uid, mission);
          // XP tăng dần theo milestone
          final xpMultiplier = (progress?.timesCompleted ?? 0) + 1;
          final xpEarned = mission.xpReward * xpMultiplier;
          return _MissionCheckResult(completed: true, xpEarned: xpEarned);
        }
        break;
    }

    // Cập nhật progress value (chưa hoàn thành)
    await _updateMissionProgress(uid, mission.id, completionCount);

    return _MissionCheckResult(completed: false, xpEarned: 0);
  }

  /// Hoàn thành mission và cộng XP
  Future<void> _completeMission(String uid, MissionModel mission) async {
    // Cộng XP cho user
    final userDto = await _userApi.getUserById(uid);
    final userData = userDto.rawData;
    final currentXp = userData['xp'] as int? ?? 0;
    final newXp = currentXp + mission.xpReward;

    // Tính level mới
    final levelDtos = await _levelApi.getAllLevelConfigs();
    final levels = levelDtos
        .map(
          (dto) => LevelConfigModel(
            id: '',
            level: dto.level,
            xpRequired: dto.xpRequired,
          ),
        )
        .toList();
    final newLevel = LevelCalculator.calculateLevelFromXp(newXp, levels);

    // Update user
    await _userApi.updateUserProfile(uid, {'xp': newXp, 'level': newLevel});

    // Mark mission completed
    await _progressApi.markCompleted(uid, mission);
  }

  /// Cập nhật progress value (chưa hoàn thành)
  Future<void> _updateMissionProgress(
    String uid,
    String missionId,
    int progressValue,
  ) async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('missionProgress')
        .doc(missionId);

    final doc = await docRef.get();
    final now = DateTime.now();

    if (!doc.exists) {
      await docRef.set({
        'missionId': missionId,
        'status': 'in_progress',
        'progressValue': progressValue,
        'timesCompleted': 0,
        'lastCompletedAt': null,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
    } else {
      await docRef.update({
        'progressValue': progressValue,
        'status': 'in_progress',
        'updatedAt': Timestamp.fromDate(now),
      });
    }
  }

  /// Cập nhật streak
  Future<void> _updateStreak(String uid) async {
    final userDto = await _userApi.getUserById(uid);
    final userData = userDto.rawData;

    final currentStreak = userData['streak'] as int? ?? 0;
    final longestStreak = userData['longestStreak'] as int? ?? 0;
    final lastActiveDate = userData['lastActiveDate'] != null
        ? (userData['lastActiveDate'] as Timestamp).toDate()
        : null;

    final streakResult = StreakCalculator.updateStreak(
      lastActiveDate: lastActiveDate,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
    );

    await _userApi.updateUserProfile(uid, {
      'streak': streakResult.newStreak,
      'longestStreak': streakResult.newLongest,
      'lastActiveDate': Timestamp.fromDate(streakResult.newLastActive),
    });
  }

  /// Lấy milestone tiếp theo cho event mission
  /// Milestones: 1, 10, 20, 50, 100, 200, 500, 1000...
  int _getNextEventMilestone(int timesCompleted, int baseValue) {
    final milestones = [1, 10, 20, 50, 100, 200, 500, 1000];
    if (timesCompleted < milestones.length) {
      return milestones[timesCompleted] * baseValue;
    }
    // Sau 1000, tăng 500 mỗi lần
    return (1000 + (timesCompleted - milestones.length + 1) * 500) * baseValue;
  }

  /// Check 2 DateTime có cùng ngày không
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

/// Kết quả check mission
class _MissionCheckResult {
  final bool completed;
  final int xpEarned;

  _MissionCheckResult({required this.completed, required this.xpEarned});
}

/// Kết quả ghi nhận learning completion
class LearningCompletionResult {
  final LearningActivityModel activity;
  final List<MissionModel> completedMissions;
  final int totalXpEarned;
  final bool streakUpdated;

  LearningCompletionResult({
    required this.activity,
    required this.completedMissions,
    required this.totalXpEarned,
    required this.streakUpdated,
  });

  bool get hasCompletedMissions => completedMissions.isNotEmpty;
}
