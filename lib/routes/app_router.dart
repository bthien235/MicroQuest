import 'package:flutter/material.dart';
import 'package:microquest/screens/auth/login_screen.dart';
import 'package:microquest/screens/auth/signup_screen.dart';
import 'package:microquest/screens/home/home_screen.dart';
import 'package:microquest/screens/leaderboard/leaderboard_screen.dart';
import 'package:microquest/screens/lesson/create_screen.dart';
import 'package:microquest/screens/profile/profile_screen.dart';
import 'package:microquest/screens/welcome/onboarding_page.dart';

class AppRouter {
  static const String onboardingRoute = '/';
  static const String loginRoute = '/login';
  static const String signupRoute = '/signup';
  static const String homeRoute = '/home';
  static const String createRoute = '/create';
  static const String leaderboardRoute = '/leaderboard';
  static const String profileRoute = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboardingRoute:
        return MaterialPageRoute(builder: (_) => const OnboardingPage());
      case loginRoute:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signupRoute:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());
      case homeRoute:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case createRoute:
        return MaterialPageRoute(builder: (_) => const CreateScreen());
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
