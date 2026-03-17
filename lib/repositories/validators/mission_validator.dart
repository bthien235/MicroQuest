import '../../core/errors/app_exception.dart';
import '../../models/mission_model.dart';

/// Validator for Mission data
class MissionValidator {
  /// Validate mission data before creating/updating
  static void validateMission({
    required String title,
    required String description,
    required MissionType type,
    required MissionScope scope,
    List<String>? classIds,
    List<String>? lessonIds,
    required String requirementType,
    required int requirementValue,
    required int xpReward,
  }) {
    // Validate title
    if (title.trim().isEmpty) {
      throw ValidationException('Tiêu đề không được để trống');
    }
    if (title.trim().length < 3) {
      throw ValidationException('Tiêu đề phải có ít nhất 3 ký tự');
    }

    // Validate description
    if (description.trim().isEmpty) {
      throw ValidationException('Mô tả không được để trống');
    }

    // Validate scope-specific requirements
    if (scope == MissionScope.classScope) {
      if (classIds == null || classIds.isEmpty) {
        throw ValidationException('Phải chọn ít nhất một lớp khi scope là class');
      }
    }

    if (scope == MissionScope.lesson) {
      if (lessonIds == null || lessonIds.isEmpty) {
        throw ValidationException('Phải chọn ít nhất một bài học khi scope là lesson');
      }
    }

    // Validate requirement type
    if (requirementType.trim().isEmpty) {
      throw ValidationException('Loại yêu cầu không được để trống');
    }

    // Validate requirement value
    if (requirementValue <= 0) {
      throw ValidationException('Giá trị yêu cầu phải lớn hơn 0');
    }

    // Validate XP reward
    if (xpReward < 0) {
      throw ValidationException('XP thưởng không thể là số âm');
    }
  }

  /// Validate mission ID
  static void validateMissionId(String missionId) {
    if (missionId.trim().isEmpty) {
      throw ValidationException('ID nhiệm vụ không được để trống');
    }
  }
}
