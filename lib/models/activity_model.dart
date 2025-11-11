class ActivityModel {
  final String id;
  final String userId;
  final String type;
  final int xpGained;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  ActivityModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.xpGained,
    required this.timestamp,
    required this.metadata,
  });
}
