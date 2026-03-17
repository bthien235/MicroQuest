import '../models/level_config_model.dart';
import '../repositories/level_repository.dart';
import 'base/base_provider.dart';
import 'base/provider_state.dart';

class LevelProvider extends BaseProvider {
  final LevelRepository _levelRepository;

  LevelProvider({LevelRepository? levelRepository})
      : _levelRepository = levelRepository ?? LevelRepository();

  ProviderState<List<LevelConfigModel>> _levelsState =
      ProviderState.idle();
  ProviderState<List<LevelConfigModel>> get levelsState => _levelsState;

  List<LevelConfigModel> get levels => _levelsState.data ?? [];

  // Lấy tất cả levels
  Future<void> fetchAllLevels() async {
    _levelsState = ProviderState.loading();
    notifyListeners();

    try {
      final levels = await _levelRepository.getAllLevels();
      _levelsState = ProviderState.success(levels);
    } catch (e) {
      _levelsState = ProviderState.error(e.toString());
    }

    notifyListeners();
  }

  // Tạo level mới
  Future<void> createLevel(int level, int xpRequired) async {
    try {
      await _levelRepository.createLevel(level, xpRequired);
      await fetchAllLevels(); // Refresh danh sách
    } catch (e) {
      rethrow;
    }
  }

  // Cập nhật level
  Future<void> updateLevel(String id, int level, int xpRequired) async {
    try {
      await _levelRepository.updateLevel(id, level, xpRequired);
      await fetchAllLevels(); // Refresh danh sách
    } catch (e) {
      rethrow;
    }
  }

  // Xóa level
  Future<void> deleteLevel(String id) async {
    try {
      await _levelRepository.deleteLevel(id);
      await fetchAllLevels(); // Refresh danh sách
    } catch (e) {
      rethrow;
    }
  }

  // Tính level từ XP
  int calculateLevelFromXp(int xp) {
    return _levelRepository.calculateLevelFromXp(xp, levels);
  }

  // Lấy level tiếp theo
  LevelConfigModel? getNextLevel(int currentLevel) {
    return _levelRepository.getNextLevel(currentLevel, levels);
  }

  // Tính XP cần để lên level tiếp theo
  int? getXpToNextLevel(int currentXp, int currentLevel) {
    return _levelRepository.getXpToNextLevel(currentXp, currentLevel, levels);
  }
}
