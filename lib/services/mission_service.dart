import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:microquest/api/level_api.dart';
import 'package:microquest/api/mission_api.dart';
import 'package:microquest/api/mission_progress_api.dart';
import 'package:microquest/api/user_api.dart';
import 'package:microquest/api/learning_activity_api.dart';
import 'package:microquest/core/helpers/level_calculator.dart';
import 'package:microquest/core/helpers/streak_calculator.dart';
import 'package:microquest/models/level_config_model.dart';
import 'package:microquest/models/mission_model.dart';
import 'package:microquest/models/mission_with_progress_model.dart';
import 'package:microquest/repositories/mappers/mission_mapper.dart';

/// Service xử lý logic missions
class MissionService {
  final MissionApi missionApi;
  final MissionProgressApi missionProgressApi;
  final UserApi userApi;
  final LevelApi levelApi;
  final LearningActivityApi learningActivityApi;

  MissionService({
    required this.missionApi,
    required this.missionProgressApi,
    required this.userApi,
    required this.levelApi,
    LearningActivityApi? learningActivityApi,
  }) : learningActivityApi = learningActivityApi ?? LearningActivityApi();

  /// Load danh sách missions cho user (kèm progress)
  ///
  /// Logic:
  /// 1. Lấy global missions (scope=global, isActive=true)
  /// 2. Lấy class missions (scope=class, classIds arrayContainsAny userClassIds, isActive=true)
  /// 3. (Optional) Lấy lesson missions
  /// 4. Gộp + loại trùng theo missionId
  /// 5. Với mỗi mission → lấy progress → trả List<MissionWithProgress>
  Future<List<MissionWithProgressModel>> loadMissionsForUser({
    required String uid,
    required List<String> userClassIds,
    List<String>? userLessonIds,
  }) async {
    try {
      // 1. Lấy global missions
      final globalMissionDtos = await missionApi.getGlobalMissions();

      // 2. Lấy class missions
      final classMissionDtos = await missionApi.getClassMissions(userClassIds);

      // 3. (Optional) Lấy lesson missions
      final lessonMissionDtos =
          userLessonIds != null && userLessonIds.isNotEmpty
          ? await missionApi.getLessonMissions(userLessonIds)
          : <dynamic>[];

      // 4. Gộp + loại trùng
      final allMissionDtos = [
        ...globalMissionDtos,
        ...classMissionDtos,
        ...lessonMissionDtos,
      ];

      // Loại trùng theo missionId
      final uniqueMissionDtos = <String, dynamic>{};
      for (final dto in allMissionDtos) {
        uniqueMissionDtos[dto.id] = dto;
      }

      // 5. Map sang MissionModel và lấy progress
      final List<MissionWithProgressModel> result = [];

      for (final dto in uniqueMissionDtos.values) {
        final mission = MissionMapper.toModel(dto);
        final progress = await missionProgressApi.getProgress(uid, mission.id);

        result.add(
          MissionWithProgressModel(mission: mission, progress: progress),
        );
      }

      return result;
    } catch (e) {
      rethrow;
    }
  }

  /// Hoàn thành mission
  ///
  /// Logic:
  /// 1. Lấy progress → kiểm tra one_time đã hoàn thành chưa
  /// 2. Lấy user
  /// 3. Cộng XP: newXp = user.xp + mission.xpReward
  /// 4. Lấy levels → tính newLevel
  /// 5. Nếu streakEligible → cập nhật streak
  /// 6. Update user (xp, level, streak, lastActiveDate)
  /// 7. Update missionProgress
  Future<void> completeMission({
    required String uid,
    required MissionModel mission,
  }) async {
    try {
      // 1. Lấy progress
      final progress = await missionProgressApi.getProgress(uid, mission.id);

      // Kiểm tra one_time đã hoàn thành
      if (mission.type == MissionType.oneTime &&
          progress?.status == 'completed') {
        // Không cộng XP nữa
        return;
      }

      // 2. Lấy user
      final userDto = await userApi.getUserById(uid);
      final userData = userDto.rawData;

      final currentXp = userData['xp'] as int? ?? 0;
      final currentStreak = userData['streak'] as int? ?? 0;
      final longestStreak = userData['longestStreak'] as int? ?? 0;
      final lastActiveDate = userData['lastActiveDate'] != null
          ? (userData['lastActiveDate'] as Timestamp).toDate()
          : null;

      // 3. Cộng XP
      final newXp = currentXp + mission.xpReward;

      // 4. Lấy levels và tính newLevel
      final levelDtos = await levelApi.getAllLevelConfigs();
      final levels = levelDtos
          .map(
            (dto) => LevelConfigModel(
              id: '', // ID không cần thiết cho việc tính toán
              level: dto.level,
              xpRequired: dto.xpRequired,
            ),
          )
          .toList();

      final newLevel = LevelCalculator.calculateLevelFromXp(newXp, levels);

      // 5. Cập nhật streak (nếu mission cho phép và chưa tăng hôm nay)
      int newStreak = currentStreak;
      int newLongest = longestStreak;
      DateTime? newLastActive = lastActiveDate;
      bool shouldUpdateStreak = false;

      if (mission.streakEligible) {
        // Kiểm tra đã tăng streak hôm nay chưa
        final hasUpdatedToday = await learningActivityApi.hasUpdatedStreakToday(
          uid,
        );

        if (!hasUpdatedToday) {
          final streakResult = StreakCalculator.updateStreak(
            lastActiveDate: lastActiveDate,
            currentStreak: currentStreak,
            longestStreak: longestStreak,
          );

          newStreak = streakResult.newStreak;
          newLongest = streakResult.newLongest;
          newLastActive = streakResult.newLastActive;
          shouldUpdateStreak = true;

          // Đánh dấu đã tăng streak hôm nay
          await learningActivityApi.markStreakUpdatedToday(uid);
        }
      }

      // 6. Update user
      final updateData = <String, dynamic>{
        'xp': newXp,
        'level': newLevel,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (shouldUpdateStreak && newLastActive != null) {
        updateData['streak'] = newStreak;
        updateData['longestStreak'] = newLongest;
        updateData['lastActiveDate'] = Timestamp.fromDate(newLastActive);
      }

      await userApi.updateUserProfile(uid, updateData);

      // 7. Update missionProgress
      await missionProgressApi.markCompleted(uid, mission);
    } catch (e) {
      rethrow;
    }
  }
}
