import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:microquest/models/mission_model.dart';
import 'package:microquest/models/mission_progress_model.dart';

/// API cho mission progress (subcollection của user)
class MissionProgressApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lấy progress của 1 mission cho user
  Future<MissionProgressModel?> getProgress(
      String uid, String missionId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('missionProgress')
          .doc(missionId)
          .get();

      if (!doc.exists) return null;
      return MissionProgressModel.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  /// Tạo hoặc cập nhật progress
  Future<void> upsertProgress(
      String uid, MissionProgressModel progress) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('missionProgress')
          .doc(progress.missionId)
          .set(progress.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  /// Lấy tất cả mission progress với status = completed
  Future<List<MissionProgressModel>> getCompletedProgress(String uid) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('missionProgress')
          .where('status', isEqualTo: 'completed')
          .get();

      return snapshot.docs
          .map((doc) => MissionProgressModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Đánh dấu mission đã hoàn thành
  Future<void> markCompleted(String uid, MissionModel mission) async {
    try {
      final docRef = _firestore
          .collection('users')
          .doc(uid)
          .collection('missionProgress')
          .doc(mission.id);

      final doc = await docRef.get();
      final now = DateTime.now();

      if (!doc.exists) {
        // Tạo mới progress
        final newProgress = MissionProgressModel(
          missionId: mission.id,
          status: 'completed',
          progressValue: mission.requirementValue,
          timesCompleted: 1,
          lastCompletedAt: now,
          createdAt: now,
          updatedAt: now,
        );
        await docRef.set(newProgress.toFirestore());
      } else {
        // Cập nhật progress hiện có
        final currentProgress = MissionProgressModel.fromFirestore(doc);

        if (mission.type == MissionType.oneTime) {
          // One-time: chỉ cập nhật status
          await docRef.update({
            'status': 'completed',
            'lastCompletedAt': Timestamp.fromDate(now),
            'updatedAt': Timestamp.fromDate(now),
          });
        } else {
          // Repeatable: tăng timesCompleted
          await docRef.update({
            'status': 'completed',
            'timesCompleted': currentProgress.timesCompleted + 1,
            'lastCompletedAt': Timestamp.fromDate(now),
            'updatedAt': Timestamp.fromDate(now),
          });
        }
      }
    } catch (e) {
      rethrow;
    }
  }
}
