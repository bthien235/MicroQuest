import 'dart:async';
import 'package:microquest/providers/base/base_provider.dart';
import 'package:microquest/providers/base/provider_state.dart';
import 'package:microquest/repositories/user_repository.dart';
import 'package:microquest/models/user_model.dart';

/// Enum cho các loại xếp hạng
enum LeaderboardType {
  longestStreak,
  xp,
  level,
}

/// Provider quản lý state cho màn hình Leaderboard
class LeaderboardProvider extends BaseProvider {
  final UserRepository _userRepository;

  LeaderboardProvider(this._userRepository);

  // State
  ProviderState<List<UserModel>> _usersState = ProviderState.idle();
  LeaderboardType _selectedType = LeaderboardType.longestStreak;
  String? _currentUserId;
  StreamSubscription<List<UserModel>>? _usersSubscription;

  // Getters
  ProviderState<List<UserModel>> get usersState => _usersState;
  LeaderboardType get selectedType => _selectedType;
  String? get currentUserId => _currentUserId;

  /// Lấy danh sách users đã sắp xếp theo loại xếp hạng
  List<UserModel> get sortedUsers {
    if (!_usersState.hasData) return [];
    
    final users = List<UserModel>.from(_usersState.data!);
    _sortUsers(users);
    return users;
  }

  /// Sắp xếp users theo loại xếp hạng
  void _sortUsers(List<UserModel> users) {
    switch (_selectedType) {
      case LeaderboardType.longestStreak:
        users.sort((a, b) => b.longestStreak.compareTo(a.longestStreak));
        break;
      case LeaderboardType.xp:
        users.sort((a, b) => b.xp.compareTo(a.xp));
        break;
      case LeaderboardType.level:
        users.sort((a, b) {
          final levelCompare = b.level.compareTo(a.level);
          if (levelCompare != 0) return levelCompare;
          return b.xp.compareTo(a.xp);
        });
        break;
    }
  }

  /// Lấy top 3 users
  List<UserModel> get top3Users {
    final sorted = sortedUsers;
    return sorted.take(3).toList();
  }

  /// Lấy top 10 users (không bao gồm top 3 vì đã hiển thị ở podium)
  List<UserModel> get top10UsersExcludeTop3 {
    final sorted = sortedUsers;
    if (sorted.length <= 3) return [];
    return sorted.skip(3).take(7).toList();
  }

  /// Lấy hạng của current user
  int? get currentUserRank {
    if (_currentUserId == null) return null;
    final sorted = sortedUsers;
    final index = sorted.indexWhere((u) => u.uid == _currentUserId);
    return index >= 0 ? index + 1 : null;
  }

  /// Kiểm tra current user có trong top 10 không
  bool get isCurrentUserInTop10 {
    final rank = currentUserRank;
    return rank != null && rank <= 10;
  }

  /// Lấy current user model
  UserModel? get currentUserModel {
    if (_currentUserId == null || !_usersState.hasData) return null;
    final sorted = sortedUsers;
    try {
      return sorted.firstWhere((u) => u.uid == _currentUserId);
    } catch (_) {
      return null;
    }
  }

  /// Lấy giá trị hiển thị theo loại xếp hạng
  String getDisplayValue(UserModel user) {
    switch (_selectedType) {
      case LeaderboardType.longestStreak:
        return '${user.longestStreak} ngày';
      case LeaderboardType.xp:
        return '${user.xp} XP';
      case LeaderboardType.level:
        return 'Lv.${user.level}';
    }
  }

  /// Lấy giá trị số để so sánh
  int getValue(UserModel user) {
    switch (_selectedType) {
      case LeaderboardType.longestStreak:
        return user.longestStreak;
      case LeaderboardType.xp:
        return user.xp;
      case LeaderboardType.level:
        return user.level;
    }
  }

  /// Set current user ID
  void setCurrentUserId(String? uid) {
    _currentUserId = uid;
  }

  /// Thay đổi loại xếp hạng
  void setLeaderboardType(LeaderboardType type) {
    if (_selectedType != type) {
      _selectedType = type;
      notifyListeners();
    }
  }

  /// Subscribe to realtime users stream
  void subscribeToUsers() {
    _usersState = ProviderState.loading();
    notifyListeners();

    _usersSubscription?.cancel();
    _usersSubscription = _userRepository.getAllUsersStream().listen(
      (users) {
        _usersState = ProviderState.success(users);
        notifyListeners();
      },
      onError: (error) {
        _usersState = ProviderState.error(error.toString());
        notifyListeners();
      },
    );
  }

  /// Unsubscribe from realtime stream
  void unsubscribeFromUsers() {
    _usersSubscription?.cancel();
    _usersSubscription = null;
  }

  /// Load tất cả users cho leaderboard (one-time fetch)
  Future<void> loadUsers() async {
    _usersState = ProviderState.loading();
    notifyListeners();

    try {
      final users = await _userRepository.getAllUsers();
      _usersState = ProviderState.success(users);
    } catch (e) {
      _usersState = ProviderState.error(e.toString());
    }

    notifyListeners();
  }

  /// Refresh data
  Future<void> refresh() async {
    await loadUsers();
  }

  @override
  void clearState() {
    unsubscribeFromUsers();
    _usersState = ProviderState.idle();
    _selectedType = LeaderboardType.longestStreak;
    _currentUserId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    unsubscribeFromUsers();
    super.dispose();
  }
}
