import 'package:cloud_firestore/cloud_firestore.dart';
import '../../api/dtos/mission_dto.dart';
import '../../models/mission_model.dart';

/// Mapper for converting between MissionDto and MissionModel
class MissionMapper {
  /// Convert DTO to Model
  static MissionModel toModel(MissionDto dto) {
    return MissionModel(
      id: dto.id,
      title: dto.title,
      description: dto.description,
      type: MissionType.fromString(dto.type),
      scope: MissionScope.fromString(dto.scope),
      classIds: dto.classIds,
      lessonIds: dto.lessonIds,
      requirementType: dto.requirementType,
      requirementValue: dto.requirementValue,
      xpReward: dto.xpReward,
      streakEligible: dto.streakEligible,
      isActive: dto.isActive,
      createdAt: dto.createdAt.toDate(),
      updatedAt: dto.updatedAt.toDate(),
    );
  }

  /// Convert Model to DTO
  static MissionDto toDto(MissionModel model) {
    return MissionDto(
      id: model.id,
      title: model.title,
      description: model.description,
      type: model.type.value,
      scope: model.scope.value,
      classIds: model.classIds,
      lessonIds: model.lessonIds,
      requirementType: model.requirementType,
      requirementValue: model.requirementValue,
      xpReward: model.xpReward,
      streakEligible: model.streakEligible,
      isActive: model.isActive,
      createdAt: Timestamp.fromDate(model.createdAt),
      updatedAt: Timestamp.fromDate(model.updatedAt),
    );
  }

  /// Convert list of DTOs to list of Models
  static List<MissionModel> toModelList(List<MissionDto> dtos) {
    return dtos.map((dto) => toModel(dto)).toList();
  }
}
