import '../api/dtos/level_config_dto.dart';
import '../api/level_api.dart';
import '../core/errors/app_exception.dart';
import '../core/errors/error_handler.dart';
import '../models/level_config_model.dart';
import 'mappers/level_config_mapper.dart';
import 'validators/level_config_validator.dart';

class LevelRepository {
  final LevelApi _levelApi;

  LevelRepository({LevelApi? levelApi}) : _levelApi = levelApi ?? LevelApi();

  // Lấy tất cả levels, sắp xếp theo level tăng dần
  Future<List<LevelConfigModel>> getAllLevels() async {
    try {
      final levelsData = await _levelApi.getAllLevels();

      final levels = levelsData.map((item) {
        final dto = LevelConfigDTO.fromMap(item['data']);
        return LevelConfigMapper.toModel(item['id'], dto);
      }).toList();

      // Sắp xếp theo level tăng dần
      levels.sort((a, b) => a.level.compareTo(b.level));

      return levels;
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  // Lấy level theo ID
  Future<LevelConfigModel?> getLevelById(String id) async {
    try {
      final levelData = await _levelApi.getLevelById(id);
      if (levelData == null) return null;

      final dto = LevelConfigDTO.fromMap(levelData['data']);
      return LevelConfigMapper.toModel(levelData['id'], dto);
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  // Tạo level mới
  Future<String> createLevel(int level, int xpRequired) async {
    try {
      // Validate
      LevelConfigValidator.validateLevelConfig(level, xpRequired);

      // Kiểm tra level đã tồn tại chưa
      final existingLevels = await getAllLevels();
      if (existingLevels.any((l) => l.level == level)) {
        throw ValidationException('Level $level đã tồn tại');
      }

      // Tạo DTO và gọi API
      final dto = LevelConfigDTO(
        level: level,
        xpRequired: xpRequired,
      );

      return await _levelApi.createLevel(dto);
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  // Cập nhật level
  Future<void> updateLevel(String id, int level, int xpRequired) async {
    try {
      // Validate
      LevelConfigValidator.validateLevelConfig(level, xpRequired);

      // Kiểm tra level có tồn tại không
      final existingLevel = await getLevelById(id);
      if (existingLevel == null) {
        throw DataException('Level không tồn tại');
      }

      // Kiểm tra level number có bị trùng với level khác không
      if (existingLevel.level != level) {
        final allLevels = await getAllLevels();
        if (allLevels.any((l) => l.id != id && l.level == level)) {
          throw ValidationException('Level $level đã tồn tại');
        }
      }

      // Tạo DTO và gọi API
      final dto = LevelConfigDTO(
        level: level,
        xpRequired: xpRequired,
      );

      await _levelApi.updateLevel(id, dto);
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  // Xóa level
  Future<void> deleteLevel(String id) async {
    try {
      final existingLevel = await getLevelById(id);
      if (existingLevel == null) {
        throw DataException('Level không tồn tại');
      }

      await _levelApi.deleteLevel(id);
    } catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    }
  }

  // Tính level từ XP
  int calculateLevelFromXp(int xp, List<LevelConfigModel> levels) {
    if (levels.isEmpty) return 1;

    // Levels đã được sort theo level tăng dần
    // Tìm level cao nhất mà xp >= xpRequired
    int currentLevel = levels.first.level;

    for (final levelConfig in levels) {
      if (xp >= levelConfig.xpRequired) {
        currentLevel = levelConfig.level;
      } else {
        break;
      }
    }

    return currentLevel;
  }

  // Lấy thông tin level tiếp theo
  LevelConfigModel? getNextLevel(int currentLevel, List<LevelConfigModel> levels) {
    final nextLevels = levels.where((l) => l.level > currentLevel).toList();
    if (nextLevels.isEmpty) return null;
    return nextLevels.first;
  }

  // Tính XP cần để lên level tiếp theo
  int? getXpToNextLevel(int currentXp, int currentLevel, List<LevelConfigModel> levels) {
    final nextLevel = getNextLevel(currentLevel, levels);
    if (nextLevel == null) return null;
    return nextLevel.xpRequired - currentXp;
  }
}
