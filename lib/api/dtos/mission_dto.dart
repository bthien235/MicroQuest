import 'package:cloud_firestore/cloud_firestore.dart';

/// Data Transfer Object for Mission
/// Used to transfer data between Firebase and Repository layer
class MissionDto {
  final String id;
  final String title;
  final String description;
  final String type;
  final String scope;
  final List<String> classIds; // Danh sách class IDs
  final List<String> lessonIds; // Danh sách lesson IDs
  final String requirementType;
  final int requirementValue;
  final int xpReward;
  final bool streakEligible;
  final bool isActive;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  MissionDto({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.scope,
    this.classIds = const [],
    this.lessonIds = const [],
    required this.requirementType,
    required this.requirementValue,
    required this.xpReward,
    required this.streakEligible,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create DTO from Firestore DocumentSnapshot
  factory MissionDto.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Xử lý backward compatibility: nếu có classId/lessonId cũ, convert sang array
    List<String> classIds = [];
    List<String> lessonIds = [];
    
    if (data['classIds'] != null) {
      classIds = List<String>.from(data['classIds'] as List);
    } else if (data['classId'] != null && data['classId'] != '') {
      // Backward compatibility: convert single classId to array
      classIds = [data['classId'] as String];
    }
    
    if (data['lessonIds'] != null) {
      lessonIds = List<String>.from(data['lessonIds'] as List);
    } else if (data['lessonId'] != null && data['lessonId'] != '') {
      // Backward compatibility: convert single lessonId to array
      lessonIds = [data['lessonId'] as String];
    }
    
    return MissionDto(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      type: data['type'] ?? 'one_time',
      scope: data['scope'] ?? 'global',
      classIds: classIds,
      lessonIds: lessonIds,
      requirementType: data['requirementType'] ?? '',
      requirementValue: data['requirementValue'] ?? 0,
      xpReward: data['xpReward'] ?? 0,
      streakEligible: data['streakEligible'] ?? false,
      isActive: data['isActive'] ?? true,
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'] ?? Timestamp.now(),
    );
  }

  /// Convert DTO to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type,
      'scope': scope,
      'classIds': classIds, // Lưu array
      'lessonIds': lessonIds, // Lưu array
      'requirementType': requirementType,
      'requirementValue': requirementValue,
      'xpReward': xpReward,
      'streakEligible': streakEligible,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
