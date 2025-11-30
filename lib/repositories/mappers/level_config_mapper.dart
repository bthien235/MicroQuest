import '../../api/dtos/level_config_dto.dart';
import '../../models/level_config_model.dart';

class LevelConfigMapper {
  static LevelConfigModel toModel(String id, LevelConfigDTO dto) {
    return LevelConfigModel(
      id: id,
      level: dto.level,
      xpRequired: dto.xpRequired,
    );
  }

  static LevelConfigDTO toDTO(LevelConfigModel model) {
    return LevelConfigDTO(
      level: model.level,
      xpRequired: model.xpRequired,
    );
  }
}
