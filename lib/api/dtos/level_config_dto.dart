class LevelConfigDTO {
  final int level;
  final int xpRequired;

  const LevelConfigDTO({
    required this.level,
    required this.xpRequired,
  });

  Map<String, dynamic> toMap() {
    return {
      'level': level,
      'xpRequired': xpRequired,
    };
  }

  factory LevelConfigDTO.fromMap(Map<String, dynamic> map) {
    return LevelConfigDTO(
      level: map['level'] as int,
      xpRequired: map['xpRequired'] as int,
    );
  }
}
