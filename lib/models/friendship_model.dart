class FriendshipModel {
  final Map<String, Friend> friends;

  FriendshipModel({
    required this.friends,
  });
}

class Friend {
  final String friendId;
  final String displayName;
  final String photoURL;
  final int totalXP;
  final DateTime addedAt;

  Friend({
    required this.friendId,
    required this.displayName,
    required this.photoURL,
    required this.totalXP,
    required this.addedAt,
  });
}
