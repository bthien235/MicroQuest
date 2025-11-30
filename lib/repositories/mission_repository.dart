import '../api/mission_api.dart';
import '../models/mission_model.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_handler.dart';
import 'mappers/mission_mapper.dart';
import 'validators/mission_validator.dart';

/// Repository for Mission business logic
/// Handles validation, mapping, and error handling
class MissionRepository {
  final MissionApi _api = MissionApi();

  /// Get all missions
  Future<List<MissionModel>> getAllMissions() async {
    try {
      final dtos = await _api.getAllMissions();
      return MissionMapper.toModelList(dtos);
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get mission by ID
  Future<MissionModel> getMissionById(String missionId) async {
    try {
      MissionValidator.validateMissionId(missionId);
      final dto = await _api.getMissionById(missionId);
      return MissionMapper.toModel(dto);
    } catch (e) {
      if (e is ValidationException) rethrow;
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Create new mission
  Future<String> createMission({
    required String title,
    required String description,
    required MissionType type,
    required MissionScope scope,
    List<String>? classIds,
    List<String>? lessonIds,
    required String requirementType,
    required int requirementValue,
    required int xpReward,
    required bool streakEligible,
    required bool isActive,
  }) async {
    try {
      // Validate input
      MissionValidator.validateMission(
        title: title,
        description: description,
        type: type,
        scope: scope,
        classIds: classIds,
        lessonIds: lessonIds,
        requirementType: requirementType,
        requirementValue: requirementValue,
        xpReward: xpReward,
      );

      // Prepare data
      final missionData = {
        'title': title.trim(),
        'description': description.trim(),
        'type': type.value,
        'scope': scope.value,
        'classIds': classIds ?? [],
        'lessonIds': lessonIds ?? [],
        'requirementType': requirementType.trim(),
        'requirementValue': requirementValue,
        'xpReward': xpReward,
        'streakEligible': streakEligible,
        'isActive': isActive,
      };

      // Create mission
      return await _api.createMission(missionData);
    } catch (e) {
      if (e is ValidationException) rethrow;
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }



  /// Update mission
  Future<void> updateMission({
    required String missionId,
    required String title,
    required String description,
    required MissionType type,
    required MissionScope scope,
    List<String>? classIds,
    List<String>? lessonIds,
    required String requirementType,
    required int requirementValue,
    required int xpReward,
    required bool streakEligible,
    required bool isActive,
  }) async {
    try {
      // Validate mission ID
      MissionValidator.validateMissionId(missionId);

      // Validate input
      MissionValidator.validateMission(
        title: title,
        description: description,
        type: type,
        scope: scope,
        classIds: classIds,
        lessonIds: lessonIds,
        requirementType: requirementType,
        requirementValue: requirementValue,
        xpReward: xpReward,
      );

      // Prepare data
      final missionData = {
        'title': title.trim(),
        'description': description.trim(),
        'type': type.value,
        'scope': scope.value,
        'classIds': classIds ?? [],
        'lessonIds': lessonIds ?? [],
        'requirementType': requirementType.trim(),
        'requirementValue': requirementValue,
        'xpReward': xpReward,
        'streakEligible': streakEligible,
        'isActive': isActive,
      };

      // Update mission
      await _api.updateMission(missionId, missionData);
    } catch (e) {
      if (e is ValidationException) rethrow;
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Delete mission
  Future<void> deleteMission(String missionId) async {
    try {
      MissionValidator.validateMissionId(missionId);
      await _api.deleteMission(missionId);
    } catch (e) {
      if (e is ValidationException) rethrow;
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get missions by type
  Future<List<MissionModel>> getMissionsByType(MissionType type) async {
    try {
      final dtos = await _api.getMissionsByType(type.value);
      return MissionMapper.toModelList(dtos);
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get missions by scope
  Future<List<MissionModel>> getMissionsByScope(MissionScope scope) async {
    try {
      final dtos = await _api.getMissionsByScope(scope.value);
      return MissionMapper.toModelList(dtos);
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get active missions
  Future<List<MissionModel>> getActiveMissions() async {
    try {
      final dtos = await _api.getActiveMissions();
      return MissionMapper.toModelList(dtos);
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Toggle mission active status
  Future<void> toggleMissionStatus(String missionId, bool isActive) async {
    try {
      MissionValidator.validateMissionId(missionId);
      await _api.toggleMissionStatus(missionId, isActive);
    } catch (e) {
      if (e is ValidationException) rethrow;
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }
}
