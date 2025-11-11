class DailyChallengeModel {
  final String id;
  final String challengeType;
  final String description;
  final int xpReward;
  final int targetCount;
  final DateTime startDate;
  final DateTime endDate;

  DailyChallengeModel({
    required this.id,
    required this.challengeType,
    required this.description,
    required this.xpReward,
    required this.targetCount,
    required this.startDate,
    required this.endDate,
  });
}

class UserChallengeModel {
  final Map<String, ChallengeProgress> challenges;

  UserChallengeModel({
    required this.challenges,
  });
}

class ChallengeProgress {
  final String challengeId;
  final int progress;
  final bool completed;
  final DateTime? completedAt;

  ChallengeProgress({
    required this.challengeId,
    required this.progress,
    required this.completed,
    this.completedAt,
  });
}
