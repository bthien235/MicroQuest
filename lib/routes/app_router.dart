import 'package:flutter/material.dart';
import 'package:microquest/screens/auth/login_screen.dart';
import 'package:microquest/screens/auth/signup_screen.dart';
import 'package:microquest/screens/auth/auth_wrapper.dart';
import 'package:microquest/screens/main_screen.dart';
import 'package:microquest/screens/welcome/onboarding_page.dart';
import 'package:microquest/screens/quest/quest_screen.dart';
import 'package:microquest/screens/learning/learning_modes_screen.dart';
import 'package:microquest/screens/learning/flashcard_learning_screen.dart';
import 'package:microquest/screens/library/create_studyset_screen.dart';
import 'package:microquest/screens/library/create_class_screen.dart';
import 'package:microquest/screens/library/class_details_screen.dart';

/// Central router for the application
/// All routes are defined here as constants and mapped to screens
class AppRouter {
  // Auth & Onboarding Routes
  static const String root = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  
  // Main Routes
  static const String home = '/home';
  
  // Quest Routes
  static const String quest = '/quest';
  
  // Learning Routes
  static const String learningModes = '/learning-modes';
  static const String flashcardLearning = '/flashcard-learning';
  
  // Library Routes
  static const String createStudySet = '/create-studyset';
  static const String createClass = '/create-class';
  static const String classDetails = '/class-details';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Auth & Onboarding
      case root:
        return MaterialPageRoute(builder: (_) => const AuthWrapper());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingPage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());
      
      // Main
      case home:
        return MaterialPageRoute(builder: (_) => const MainScreen());
      
      // Quest
      case quest:
        return MaterialPageRoute(builder: (_) => const QuestScreen());
      
      // Learning
      case learningModes:
        return MaterialPageRoute(builder: (_) => const LearningModesScreen());
      case flashcardLearning:
        return MaterialPageRoute(builder: (_) => const FlashcardLearningScreen());
      
      // Library
      case createStudySet:
        return MaterialPageRoute(builder: (_) => const CreateStudySetScreen());
      case createClass:
        return MaterialPageRoute(builder: (_) => const CreateClassScreen());
      case classDetails:
        return MaterialPageRoute(builder: (_) => const ClassDetailsScreen());
      
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: const Color(0xFF0A1628),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Route not found',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No route defined for ${settings.name}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}
