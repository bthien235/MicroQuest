class FriendshipModel {
  final Map<String, Friend> friends;

  FriendshipModel({required this.friends});
}

class Friend {
  final String friendId;
  final String displayName;
  final String? avatarUrl;
  final int xp; // Đổi từ totalXP sang xp
  final DateTime addedAt;

  Friend({
    required this.friendId,
    required this.displayName,
    this.avatarUrl,
    required this.xp,
    required this.addedAt,
  });
}
