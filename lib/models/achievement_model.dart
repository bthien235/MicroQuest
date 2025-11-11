class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int requiredCount;
  final int xpReward;
  final String category;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requiredCount,
    required this.xpReward,
    required this.category,
  });
}
