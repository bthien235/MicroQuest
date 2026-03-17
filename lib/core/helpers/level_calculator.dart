import 'package:microquest/models/level_config_model.dart';

/// Helper tính level từ XP
class LevelCalculator {
  /// Tính level từ XP dựa trên danh sách level configs
  /// 
  /// Logic:
  /// - Sort levels theo xpRequired ASC
  /// - Trả về level cao nhất mà xp >= xpRequired
  /// - Nếu không có level nào phù hợp, trả về level 1
  static int calculateLevelFromXp(int xp, List<LevelConfigModel> levels) {
    if (levels.isEmpty) return 1;

    // Sort theo xpRequired tăng dần
    final sortedLevels = List<LevelConfigModel>.from(levels)
      ..sort((a, b) => a.xpRequired.compareTo(b.xpRequired));

    // Tìm level cao nhất mà xp >= xpRequired
    int currentLevel = 1;
    for (final levelConfig in sortedLevels) {
      if (xp >= levelConfig.xpRequired) {
        currentLevel = levelConfig.level;
      } else {
        break;
      }
    }

    return currentLevel;
  }

  /// Tính XP cần thiết để lên level tiếp theo
  static int? getXpForNextLevel(int currentXp, List<LevelConfigModel> levels) {
    if (levels.isEmpty) return null;

    final sortedLevels = List<LevelConfigModel>.from(levels)
      ..sort((a, b) => a.xpRequired.compareTo(b.xpRequired));

    // Tìm level tiếp theo
    for (final levelConfig in sortedLevels) {
      if (currentXp < levelConfig.xpRequired) {
        return levelConfig.xpRequired;
      }
    }

    // Đã đạt max level
    return null;
  }

  /// Tính phần trăm tiến độ đến level tiếp theo
  static double getProgressToNextLevel(
      int currentXp, List<LevelConfigModel> levels) {
    if (levels.isEmpty) return 0.0;

    final sortedLevels = List<LevelConfigModel>.from(levels)
      ..sort((a, b) => a.xpRequired.compareTo(b.xpRequired));

    // Tìm level hiện tại và level tiếp theo
    int currentLevelXp = 0;
    int? nextLevelXp;

    for (int i = 0; i < sortedLevels.length; i++) {
      if (currentXp >= sortedLevels[i].xpRequired) {
        currentLevelXp = sortedLevels[i].xpRequired;
        if (i + 1 < sortedLevels.length) {
          nextLevelXp = sortedLevels[i + 1].xpRequired;
        }
      } else {
        break;
      }
    }

    if (nextLevelXp == null) return 1.0; // Max level

    final xpInCurrentLevel = currentXp - currentLevelXp;
    final xpNeededForNextLevel = nextLevelXp - currentLevelXp;

    return xpInCurrentLevel / xpNeededForNextLevel;
  }
}
