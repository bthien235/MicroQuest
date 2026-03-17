import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/auth_wrapper.dart';
import '../screens/main_screen.dart';
import '../screens/welcome/onboarding_page.dart';
import '../screens/mission/mission_screen.dart';
import '../screens/learning/learning_modes_screen.dart';
import '../screens/learning/flashcard_learning_screen.dart';
import '../screens/learning/quiz_learning_screen.dart';
import '../screens/library/create_studyset_screen.dart';
import '../screens/library/create_class_screen.dart';
import '../screens/library/class_details_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/change_password_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../models/class_model.dart';
import '../models/lesson_model.dart';
import '../models/card_model.dart';
import '../widgets/common/error_view.dart';
import '../core/constants/app_colors.dart';
import 'route_names.dart';
import 'route_guards.dart';

/// Central router for the application
/// Uses RouteNames constants and RouteGuards for validation
class AppRouter {
  // Private constructor to prevent instantiation
  AppRouter._();

  /// Generate route based on settings
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ============ Auth & Onboarding ============
      case RouteNames.root:
        return _buildRoute(const AuthWrapper());

      case RouteNames.onboarding:
        return _buildRoute(const OnboardingPage());

      case RouteNames.login:
        return _buildRoute(const LoginScreen());

      case RouteNames.signup:
        return _buildRoute(const SignUpScreen());

      // ============ Main ============
      case RouteNames.home:
        final args = settings.arguments as Map<String, dynamic>?;
        final initialTabIndex = args?['initialTabIndex'] as int? ?? 0;
        return _buildRoute(MainScreen(initialTabIndex: initialTabIndex));

      // ============ Mission ============
      case RouteNames.mission:
        return _buildRoute(const MissionScreen());

      // ============ Learning ============
      case RouteNames.learningModes:
        // Support both old format (LessonModel) and new format (Map)
        if (settings.arguments is LessonModel) {
          final lesson = settings.arguments as LessonModel;
          return _buildRoute(LearningModesScreen(lesson: lesson));
        }
        final args = settings.arguments as Map<String, dynamic>?;
        if (args != null && args['lesson'] is LessonModel) {
          final lesson = args['lesson'] as LessonModel;
          final fromClass = args['fromClass'] as bool? ?? false;
          final classId = args['classId'] as String?;
          return _buildRoute(
            LearningModesScreen(lesson: lesson, fromClass: fromClass, classId: classId),
          );
        }
        return _errorRoute('Invalid lesson data');

      case RouteNames.flashcardLearning:
        final args = settings.arguments as Map<String, dynamic>?;
        if (RouteGuards.validateFlashcardArgs(args)) {
          final lesson = args!['lesson'] as LessonModel;
          final cards = args['cards'] as List<CardModel>;
          final classId = args['classId'] as String?;
          return _buildRoute(
            FlashcardLearningScreen(lesson: lesson, cards: cards, classId: classId),
          );
        }
        return _errorRoute('Invalid flashcard learning data');

      case RouteNames.quizLearning:
        final args = settings.arguments as Map<String, dynamic>?;
        if (RouteGuards.validateFlashcardArgs(args)) {
          final lesson = args!['lesson'] as LessonModel;
          final cards = args['cards'] as List<CardModel>;
          final classId = args['classId'] as String?;
          return _buildRoute(QuizLearningScreen(lesson: lesson, cards: cards, classId: classId));
        }
        return _errorRoute('Invalid quiz learning data');

      // ============ Library ============
      case RouteNames.createStudySet:
        return _buildRoute(const CreateStudySetScreen());

      case RouteNames.createClass:
        // Check if editing existing class
        final classModel = settings.arguments as ClassModel?;
        if (classModel != null && RouteGuards.validateClassModel(classModel)) {
          return _buildRoute(CreateClassScreen(classToEdit: classModel));
        }
        return _buildRoute(const CreateClassScreen());

      case RouteNames.classDetails:
        final classModel = settings.arguments as ClassModel?;
        if (RouteGuards.validateClassModel(classModel)) {
          return _buildRoute(ClassDetailsScreen(classModel: classModel!));
        }
        return _buildRoute(const ClassDetailsScreen());

      // ============ Profile ============
      case RouteNames.editProfile:
        return _buildRoute(const EditProfileScreen());

      case RouteNames.changePassword:
        return _buildRoute(const ChangePasswordScreen());

      // ============ Admin ============
      case RouteNames.adminDashboard:
        return _buildRoute(const AdminDashboardScreen());

      // ============ Default (Not Found) ============
      default:
        return _errorRoute('Route not found: ${settings.name}');
    }
  }

  /// Build a MaterialPageRoute with consistent settings
  static MaterialPageRoute _buildRoute(Widget screen) {
    return MaterialPageRoute(builder: (_) => screen);
  }

  /// Build error route for invalid navigation
  static MaterialPageRoute _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        backgroundColor: AppColors.primaryBackground,
        body: ErrorView(
          message: 'Navigation Error',
          details: message,
          onBack: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
