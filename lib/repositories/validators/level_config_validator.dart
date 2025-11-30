import '../../core/errors/app_exception.dart';

class LevelConfigValidator {
  static void validateLevel(int level) {
    if (level < 1) {
      throw ValidationException('Level phải lớn hơn hoặc bằng 1');
    }
  }

  static void validateXpRequired(int xpRequired) {
    if (xpRequired < 0) {
      throw ValidationException('XP yêu cầu không được âm');
    }
  }

  static void validateLevelConfig(int level, int xpRequired) {
    validateLevel(level);
    validateXpRequired(xpRequired);
  }
}
