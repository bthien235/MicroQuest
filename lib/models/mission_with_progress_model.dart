import 'mission_model.dart';
import 'mission_progress_model.dart';

/// Model kết hợp Mission và Progress của user
class MissionWithProgressModel {
  final MissionModel mission;
  final MissionProgressModel? progress;

  MissionWithProgressModel({required this.mission, this.progress});

  /// Kiểm tra mission one_time đã hoàn thành chưa
  bool get isCompletedOneTime {
    if (mission.type != MissionType.oneTime) return false;
    return progress?.status == 'completed';
  }

  /// Kiểm tra mission daily đã hoàn thành hôm nay chưa
  bool get isCompletedToday {
    if (progress?.lastCompletedAt == null) return false;
    final lastCompleted = progress!.lastCompletedAt!;
    final now = DateTime.now();
    return lastCompleted.year == now.year &&
        lastCompleted.month == now.month &&
        lastCompleted.day == now.day;
  }

  /// Kiểm tra mission có thể lặp lại không
  bool get canRepeat {
    // daily và event có thể lặp lại
    return mission.type == MissionType.daily ||
        mission.type == MissionType.event;
  }

  /// Kiểm tra progress đã đạt yêu cầu chưa
  bool get hasMetRequirement {
    if (progress == null) return false;

    final target = mission.type == MissionType.event
        ? nextEventMilestone
        : mission.requirementValue;

    return progress!.progressValue >= target;
  }

  /// Kiểm tra mission có thể hoàn thành không (đã đạt yêu cầu và chưa nhận thưởng)
  bool get canComplete {
    // One-time đã hoàn thành thì không thể hoàn thành nữa
    if (isCompletedOneTime) return false;
    // Daily đã hoàn thành hôm nay thì không thể hoàn thành nữa
    if (mission.type == MissionType.daily && isCompletedToday) return false;
    // Phải đạt yêu cầu mới có thể hoàn thành
    return hasMetRequirement;
  }

  /// Kiểm tra mission có nên hiển thị không
  /// One-time đã hoàn thành thì ẩn đi
  bool get shouldDisplay {
    if (mission.type == MissionType.oneTime && isCompletedOneTime) {
      return false;
    }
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

  /// Lấy milestone tiếp theo cho event mission
  int get nextEventMilestone {
    if (mission.type != MissionType.event) return mission.requirementValue;

    final milestones = [1, 10, 20, 50, 100, 200, 500, 1000];
    final timesCompleted = completedCount;

    if (timesCompleted < milestones.length) {
      return milestones[timesCompleted] * mission.requirementValue;
    }
    // Sau 1000, tăng 500 mỗi lần
    return (1000 + (timesCompleted - milestones.length + 1) * 500) *
        mission.requirementValue;
  }

  /// Lấy XP reward hiện tại (event mission có XP tăng dần)
  int get currentXpReward {
    if (mission.type != MissionType.event) return mission.xpReward;
    // Event mission: XP tăng theo số lần hoàn thành
    return mission.xpReward * (completedCount + 1);
  }

  /// Progress percentage (0.0 - 1.0)
  double get progressPercent {
    if (progress == null) return 0.0;

    final target = mission.type == MissionType.event
        ? nextEventMilestone
        : mission.requirementValue;

    if (target <= 0) return 0.0;
    return (progress!.progressValue / target).clamp(0.0, 1.0);
  }
}
