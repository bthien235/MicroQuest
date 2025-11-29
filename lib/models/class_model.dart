class ClassModel {
  final String id;
  final String name;
  final String description;
  final String teacherId;
  final String teacherName;
  final List<String> memberIds;
  final List<String> lessonIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final String? shareCode;

  ClassModel({
    required this.id,
    required this.name,
    required this.description,
    required this.teacherId,
    required this.teacherName,
    required this.memberIds,
    required this.lessonIds,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    this.shareCode,
  });

  // Create a copy with updated fields
  ClassModel copyWith({
    String? id,
    String? name,
    String? description,
    String? teacherId,
    String? teacherName,
    List<String>? memberIds,
    List<String>? lessonIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    String? shareCode,
  }) {
    return ClassModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      memberIds: memberIds ?? this.memberIds,
      lessonIds: lessonIds ?? this.lessonIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      shareCode: shareCode ?? this.shareCode,
    );
  }

  // Get member count
  int get memberCount => memberIds.length;

  // Get lesson count
  int get lessonCount => lessonIds.length;

  @override
  String toString() {
    return 'ClassModel(id: $id, name: $name, teacherId: $teacherId, memberCount: $memberCount, shareCode: $shareCode)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClassModel &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.teacherId == teacherId &&
        other.teacherName == teacherName &&
        _listEquals(other.memberIds, memberIds) &&
        _listEquals(other.lessonIds, lessonIds) &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.isActive == isActive &&
        other.shareCode == shareCode;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        description.hashCode ^
        teacherId.hashCode ^
        teacherName.hashCode ^
        memberIds.hashCode ^
        lessonIds.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        isActive.hashCode ^
        shareCode.hashCode;
  }

  // Helper method to compare lists
  bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
