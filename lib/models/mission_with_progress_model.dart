import 'mission_model.dart';
import 'mission_progress_model.dart';

/// Model kết hợp Mission và Progress của user
class MissionWithProgressModel {
  final MissionModel mission;
  final MissionProgressModel? progress;

  MissionWithProgressModel({
    required this.mission,
    this.progress,
  });

  /// Kiểm tra mission one_time đã hoàn thành chưa
  bool get isCompletedOneTime {
    if (mission.type != MissionType.oneTime) return false;
    return progress?.status == 'completed';
  }

  /// Kiểm tra mission có thể lặp lại không
  bool get canRepeat {
    // daily và event có thể lặp lại
    return mission.type == MissionType.daily || mission.type == MissionType.event;
  }

  /// Kiểm tra mission có thể hoàn thành không
  bool get canComplete {
    // One-time đã hoàn thành thì không thể hoàn thành nữa
    if (isCompletedOneTime) return false;
    return true;
  }

  /// Số lần đã hoàn thành
  int get completedCount {
    return progress?.timesCompleted ?? 0;
  }

  /// Trạng thái hiện tại
  String get currentStatus {
    return progress?.status ?? 'not_started';
  }
}
