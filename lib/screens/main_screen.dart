import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/screens/home/home_screen.dart';
import 'package:microquest/screens/leaderboard/leaderboard_screen.dart';
import 'package:microquest/screens/library/library_screen.dart';
import 'package:microquest/screens/profile/profile_screen.dart';
import 'package:microquest/widgets/custom_bottom_nav.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/user_provider.dart';

class MainScreen extends StatefulWidget {
  final int initialTabIndex;

  const MainScreen({super.key, this.initialTabIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex;
    _startRealtimeListeners();
  }

  /// Bắt đầu lắng nghe realtime changes cho user data (streak, xp, lessonCompletions)
  void _startRealtimeListeners() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryStartListening();
    });
  }

  /// Thử bắt đầu listening, retry nếu user chưa có
  void _tryStartListening() async {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    final uid = authProvider.user?.uid;
    
    if (uid != null && uid.isNotEmpty) {
      userProvider.startListeningToUserChanges(uid);
      // Sync level với XP thực tế khi vào app
      await userProvider.syncUserLevel();
    } else {
      // Retry sau 500ms nếu user chưa load xong
      Future.delayed(const Duration(milliseconds: 500), () async {
        if (mounted) {
          final retryUid = context.read<AuthProvider>().user?.uid;
          if (retryUid != null && retryUid.isNotEmpty) {
            context.read<UserProvider>().startListeningToUserChanges(retryUid);
            // Sync level với XP thực tế
            await context.read<UserProvider>().syncUserLevel();
          }
        }
      });
    }
  }

  static const List<Widget> _widgetOptions = <Widget>[
    HomeScreen(),
    LibraryScreen(),
    LeaderboardScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _widgetOptions),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
