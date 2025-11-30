class LevelConfigModel {
  final String id;
  final int level;
  final int xpRequired;

  const LevelConfigModel({
    required this.id,
    required this.level,
    required this.xpRequired,
  });

  LevelConfigModel copyWith({
    String? id,
    int? level,
    int? xpRequired,
  }) {
    return LevelConfigModel(
      id: id ?? this.id,
      level: level ?? this.level,
      xpRequired: xpRequired ?? this.xpRequired,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is LevelConfigModel &&
        other.id == id &&
        other.level == level &&
        other.xpRequired == xpRequired;
  }

  @override
  int get hashCode => id.hashCode ^ level.hashCode ^ xpRequired.hashCode;

  @override
  String toString() =>
      'LevelConfigModel(id: $id, level: $level, xpRequired: $xpRequired)';
}
