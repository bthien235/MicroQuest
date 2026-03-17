import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums/learning_mode.dart';

/// Model cho learning activity của user
/// Lưu trữ số lần hoàn thành mỗi chế độ học trong ngày
class LearningActivityModel {
  final String odateId; // Format: yyyy-MM-dd
  final Map<String, int> modeCompletions; // {flashcard: 5, quiz: 3, ...}
  final int totalCompletions;
  final bool streakUpdatedToday; // Đã tăng streak hôm nay chưa
  final DateTime createdAt;
  final DateTime updatedAt;

  LearningActivityModel({
    required this.odateId,
    required this.modeCompletions,
    required this.totalCompletions,
    required this.streakUpdatedToday,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LearningActivityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LearningActivityModel(
      odateId: doc.id,
      modeCompletions: Map<String, int>.from(data['modeCompletions'] ?? {}),
      totalCompletions: data['totalCompletions'] ?? 0,
      streakUpdatedToday: data['streakUpdatedToday'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'modeCompletions': modeCompletions,
      'totalCompletions': totalCompletions,
      'streakUpdatedToday': streakUpdatedToday,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Lấy số lần hoàn thành theo mode
  int getCompletionCount(LearningMode mode) {
    return modeCompletions[mode.toJson()] ?? 0;
  }

  /// Lấy số lần hoàn thành theo mode string
  int getCompletionCountByString(String modeString) {
    return modeCompletions[modeString] ?? 0;
  }

  LearningActivityModel copyWith({
    String? odateId,
    Map<String, int>? modeCompletions,
    int? totalCompletions,
    bool? streakUpdatedToday,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LearningActivityModel(
      odateId: odateId ?? this.odateId,
      modeCompletions: modeCompletions ?? this.modeCompletions,
      totalCompletions: totalCompletions ?? this.totalCompletions,
      streakUpdatedToday: streakUpdatedToday ?? this.streakUpdatedToday,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Tạo dateId từ DateTime
  static String createDateId(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Tạo model mới cho ngày hôm nay
  static LearningActivityModel createNew() {
    final now = DateTime.now();
    return LearningActivityModel(
      odateId: createDateId(now),
      modeCompletions: {},
      totalCompletions: 0,
      streakUpdatedToday: false,
      createdAt: now,
      updatedAt: now,
    );
  }
}
