import 'package:cloud_firestore/cloud_firestore.dart';

/// Model cho mission progress của user
class MissionProgressModel {
  final String missionId;
  final String status; // "not_started" | "in_progress" | "completed"
  final int progressValue;
  final int timesCompleted;
  final DateTime? lastCompletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  MissionProgressModel({
    required this.missionId,
    required this.status,
    required this.progressValue,
    required this.timesCompleted,
    this.lastCompletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MissionProgressModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MissionProgressModel(
      missionId: data['missionId'] ?? '',
      status: data['status'] ?? 'not_started',
      progressValue: data['progressValue'] ?? 0,
      timesCompleted: data['timesCompleted'] ?? 0,
      lastCompletedAt: data['lastCompletedAt'] != null
          ? (data['lastCompletedAt'] as Timestamp).toDate()
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'missionId': missionId,
      'status': status,
      'progressValue': progressValue,
      'timesCompleted': timesCompleted,
      'lastCompletedAt':
          lastCompletedAt != null ? Timestamp.fromDate(lastCompletedAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  MissionProgressModel copyWith({
    String? missionId,
    String? status,
    int? progressValue,
    int? timesCompleted,
    DateTime? lastCompletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MissionProgressModel(
      missionId: missionId ?? this.missionId,
      status: status ?? this.status,
      progressValue: progressValue ?? this.progressValue,
      timesCompleted: timesCompleted ?? this.timesCompleted,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
