/// Model cho cấu hình level
class LevelConfigModel {
  final String id;
  final int level;
  final int xpRequired;

  LevelConfigModel({
    required this.id,
    required this.level,
    required this.xpRequired,
  });

  factory LevelConfigModel.fromMap(String id, Map<String, dynamic> map) {
    return LevelConfigModel(
      id: id,
      level: map['level'] ?? 1,
      xpRequired: map['xpRequired'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'level': level,
      'xpRequired': xpRequired,
    };
  }
}
