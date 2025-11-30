/// Domain model for Mission
/// Represents a mission/quest in the application
class MissionModel {
  final String id;
  final String title;
  final String description;
  final MissionType type;
  final MissionScope scope;
  final List<String> classIds; // Danh sách class IDs (khi scope = class)
  final List<String> lessonIds; // Danh sách lesson IDs (khi scope = lesson)
  final String requirementType;
  final int requirementValue;
  final int xpReward;
  final bool streakEligible;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  MissionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.scope,
    this.classIds = const [], // Default empty list
    this.lessonIds = const [], // Default empty list
    required this.requirementType,
    required this.requirementValue,
    required this.xpReward,
    required this.streakEligible,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Copy with method for immutability
  MissionModel copyWith({
    String? id,
    String? title,
    String? description,
    MissionType? type,
    MissionScope? scope,
    List<String>? classIds,
    List<String>? lessonIds,
    String? requirementType,
    int? requirementValue,
    int? xpReward,
    bool? streakEligible,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MissionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      scope: scope ?? this.scope,
      classIds: classIds ?? this.classIds,
      lessonIds: lessonIds ?? this.lessonIds,
      requirementType: requirementType ?? this.requirementType,
      requirementValue: requirementValue ?? this.requirementValue,
      xpReward: xpReward ?? this.xpReward,
      streakEligible: streakEligible ?? this.streakEligible,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Backward compatibility getters
  String? get classId => classIds.isNotEmpty ? classIds.first : null;
  String? get lessonId => lessonIds.isNotEmpty ? lessonIds.first : null;
}

/// Mission type enum
enum MissionType {
  daily('daily', 'Hàng ngày'),
  oneTime('one_time', 'Một lần'),
  event('event', 'Sự kiện');

  final String value;
  final String displayName;

  const MissionType(this.value, this.displayName);

  static MissionType fromString(String value) {
    return MissionType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => MissionType.oneTime,
    );
  }
}

/// Mission scope enum
enum MissionScope {
  global('global', 'Toàn cục'),
  classScope('class', 'Lớp học'),
  lesson('lesson', 'Bài học');

  final String value;
  final String displayName;

  const MissionScope(this.value, this.displayName);

  static MissionScope fromString(String value) {
    return MissionScope.values.firstWhere(
      (scope) => scope.value == value,
      orElse: () => MissionScope.global,
    );
  }
}
