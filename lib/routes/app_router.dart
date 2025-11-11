import 'package:flutter/material.dart';
import 'package:microquest/screens/home/home_screen.dart';
import 'package:microquest/screens/leaderboard/leaderboard_screen.dart';
import 'package:microquest/screens/profile/profile_screen.dart';

class AppRouter {
  static const String homeRoute = '/home';
  static const String leaderboardRoute = '/leaderboard';
  static const String profileRoute = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case homeRoute:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case leaderboardRoute:
        return MaterialPageRoute(builder: (_) => const LeaderboardScreen());
      case profileRoute:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
