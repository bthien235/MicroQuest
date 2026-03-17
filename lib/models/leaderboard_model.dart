class LeaderboardModel {
  final String leagueId;
  final String leagueName;
  final DateTime weekStartDate;
  final DateTime weekEndDate;
  final String status;
  final Map<String, Participant> participants;

  LeaderboardModel({
    required this.leagueId,
    required this.leagueName,
    required this.weekStartDate,
    required this.weekEndDate,
    required this.status,
    required this.participants,
  });
}

class Participant {
  final String userId;
  final String displayName;
  final String? avatarUrl; // Đổi từ photoURL sang avatarUrl
  final int weeklyXP;
  final int rank;
  final bool isPromoted;
  final bool isDemoted;

  Participant({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    required this.weeklyXP,
    required this.rank,
    required this.isPromoted,
    required this.isDemoted,
  });
}
