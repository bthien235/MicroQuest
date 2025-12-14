import '../models/mission_model.dart';
import '../models/mission_with_progress_model.dart';
import '../models/enums/learning_mode.dart';
import '../repositories/mission_repository.dart';
import '../services/mission_service.dart';
import '../services/learning_activity_service.dart';
import '../api/mission_api.dart';
import '../api/mission_progress_api.dart';
import '../api/user_api.dart';
import '../api/level_api.dart';
import '../api/learning_activity_api.dart';
import '../core/errors/error_handler.dart';
import 'base/base_provider.dart';
import 'base/provider_state.dart';

/// Provider for Mission state management
/// Extends BaseProvider for consistent behavior
class MissionProvider extends BaseProvider {
  final MissionRepository _repository = MissionRepository();
  late final MissionService _missionService;
  late final LearningActivityService _learningActivityService;

  MissionProvider() {
    _missionService = MissionService(
      missionApi: MissionApi(),
      missionProgressApi: MissionProgressApi(),
      userApi: UserApi(),
      levelApi: LevelApi(),
      learningActivityApi: LearningActivityApi(),
    );
    _learningActivityService = LearningActivityService();
  }

  // State
  ProviderState<List<MissionModel>> _missionsState = ProviderState.idle();
  ProviderState<MissionModel> _missionState = ProviderState.idle();
  ProviderState<List<MissionWithProgressModel>> _userMissionsState =
      ProviderState.idle();
  String? _errorMessage;

  // Getters
  ProviderState<List<MissionModel>> get missionsState => _missionsState;
  ProviderState<MissionModel> get missionState => _missionState;
  ProviderState<List<MissionWithProgressModel>> get userMissionsState =>
      _userMissionsState;
  List<MissionModel> get missions => _missionsState.data ?? [];
  List<MissionWithProgressModel> get userMissions =>
      _userMissionsState.data ?? [];
  MissionModel? get currentMission => _missionState.data;
  String? get errorMessage => _errorMessage;
  bool get isLoading =>
      _missionsState.isLoading ||
      _missionState.isLoading ||
      _userMissionsState.isLoading;

  /// Get all missions
  Future<void> getAllMissions() async {
    _missionsState = ProviderState.loading();
    _errorMessage = null;
    notifyListeners();

    try {
      final missions = await _repository.getAllMissions();
      _missionsState = ProviderState.success(missions);
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      _missionsState = ProviderState.error(_errorMessage!);
      notifyListeners();
    }
  }

  /// Get mission by ID
  Future<void> getMissionById(String missionId) async {
    _missionState = ProviderState.loading();
    _errorMessage = null;
    notifyListeners();

    try {
      final mission = await _repository.getMissionById(missionId);
      _missionState = ProviderState.success(mission);
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      _missionState = ProviderState.error(_errorMessage!);
      notifyListeners();
    }
  }

  /// Create new mission
  Future<bool> createMission({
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
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.createMission(
        title: title,
        description: description,
        type: type,
        scope: scope,
        classIds: classIds,
        lessonIds: lessonIds,
        requirementType: requirementType,
        requirementValue: requirementValue,
        xpReward: xpReward,
        streakEligible: streakEligible,
        isActive: isActive,
      );

      // Reload missions after creating
      await getAllMissions();
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      notifyListeners();
      return false;
    }
  }

  /// Update mission
  Future<bool> updateMission({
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
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateMission(
        missionId: missionId,
        title: title,
        description: description,
        type: type,
        scope: scope,
        classIds: classIds,
        lessonIds: lessonIds,
        requirementType: requirementType,
        requirementValue: requirementValue,
        xpReward: xpReward,
        streakEligible: streakEligible,
        isActive: isActive,
      );

      // Reload missions after updating
      await getAllMissions();
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      notifyListeners();
      return false;
    }
  }

  /// Delete mission
  Future<bool> deleteMission(String missionId) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteMission(missionId);

      // Reload missions after deleting
      await getAllMissions();
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      notifyListeners();
      return false;
    }
  }

  /// Toggle mission active status
  Future<bool> toggleMissionStatus(String missionId, bool isActive) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.toggleMissionStatus(missionId, isActive);

      // Reload missions after toggling
      await getAllMissions();
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      notifyListeners();
      return false;
    }
  }

  /// Load missions cho user (kèm progress)
  Future<void> loadUserMissions(String uid, List<String> userClassIds) async {
    _userMissionsState = ProviderState.loading();
    _errorMessage = null;
    notifyListeners();

    try {
      final missions = await _missionService.loadMissionsForUser(
        uid: uid,
        userClassIds: userClassIds,
      );
      _userMissionsState = ProviderState.success(missions);
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      _userMissionsState = ProviderState.error(_errorMessage!);
      notifyListeners();
    }
  }

  /// Hoàn thành mission (cộng XP, tính level, cập nhật streak)
  Future<bool> completeMission(String uid, MissionModel mission) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _missionService.completeMission(uid: uid, mission: mission);

      // Reload user missions sau khi hoàn thành
      final currentMissions = _userMissionsState.data ?? [];
      final userClassIds = currentMissions
          .expand((m) => m.mission.classIds)
          .toSet()
          .toList();

      await loadUserMissions(uid, userClassIds);
      return true;
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      notifyListeners();
      return false;
    }
  }

  /// Ghi nhận hoàn thành một chế độ học
  /// Tự động check và complete các missions liên quan
  /// Trả về kết quả bao gồm XP earned và missions completed
  Future<LearningCompletionResult?> recordLearningCompletion({
    required String uid,
    required LearningMode mode,
    required List<String> userClassIds,
    String? lessonId,
  }) async {
    _errorMessage = null;

    try {
      final result = await _learningActivityService.recordLearningCompletion(
        uid: uid,
        mode: mode,
        userClassIds: userClassIds,
        lessonId: lessonId,
      );

      // Reload user missions nếu có mission được hoàn thành
      if (result.hasCompletedMissions) {
        await loadUserMissions(uid, userClassIds);
      }

      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = ErrorHandler.handleGenericError(e);
      notifyListeners();
      return null;
    }
  }

  /// Clear state
  @override
  void clearState() {
    _missionsState = ProviderState.idle();
    _missionState = ProviderState.idle();
    _userMissionsState = ProviderState.idle();
    _errorMessage = null;
    notifyListeners();
  }
}
