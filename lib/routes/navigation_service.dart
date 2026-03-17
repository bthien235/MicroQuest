import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../models/lesson_model.dart';
import '../models/card_model.dart';
import 'route_names.dart';

/// Navigation service for type-safe navigation
/// Provides helper methods for navigating between screens
class NavigationService {
  // Global navigator key
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Private constructor to prevent instantiation
  NavigationService._();

  /// Get current context
  static BuildContext? get context => navigatorKey.currentContext;

  // ============ Auth & Onboarding Navigation ============

  /// Navigate to onboarding screen
  static Future<void> toOnboarding() {
    return navigatorKey.currentState!.pushNamed(RouteNames.onboarding);
  }

  /// Navigate to login screen
  static Future<void> toLogin() {
    return navigatorKey.currentState!.pushNamed(RouteNames.login);
  }

  /// Navigate to signup screen
  static Future<void> toSignup() {
    return navigatorKey.currentState!.pushNamed(RouteNames.signup);
  }

  /// Navigate to home screen (replace)
  static Future<void> toHome({bool replace = false}) {
    if (replace) {
      return navigatorKey.currentState!.pushReplacementNamed(RouteNames.home);
    }
    return navigatorKey.currentState!.pushNamed(RouteNames.home);
  }

  // ============ Mission Navigation ============

  /// Navigate to mission screen
  static Future<void> toMission() {
    return navigatorKey.currentState!.pushNamed(RouteNames.mission);
  }

  // ============ Learning Navigation ============

  /// Navigate to learning modes screen
  /// Set [fromClass] to true when navigating from class details
  /// Returns result (true if lesson was deleted)
  static Future<dynamic> toLearningModes(LessonModel lesson, {bool fromClass = false, String? classId}) {
    return navigatorKey.currentState!.pushNamed(
      RouteNames.learningModes,
      arguments: {'lesson': lesson, 'fromClass': fromClass, 'classId': classId},
    );
  }

  /// Navigate to flashcard learning screen
  static Future<void> toFlashcardLearning({
    required LessonModel lesson,
    required List<CardModel> cards,
    String? classId,
  }) {
    return navigatorKey.currentState!.pushNamed(
      RouteNames.flashcardLearning,
      arguments: {'lesson': lesson, 'cards': cards, 'classId': classId},
    );
  }

  /// Navigate to quiz learning screen
  static Future<void> toQuizLearning({
    required LessonModel lesson,
    required List<CardModel> cards,
    String? classId,
  }) {
    return navigatorKey.currentState!.pushNamed(
      RouteNames.quizLearning,
      arguments: {'lesson': lesson, 'cards': cards, 'classId': classId},
    );
  }

  // ============ Library Navigation ============

  /// Navigate to create study set screen
  static Future<void> toCreateStudySet() {
    return navigatorKey.currentState!.pushNamed(RouteNames.createStudySet);
  }

  /// Navigate to create class screen
  static Future<void> toCreateClass({ClassModel? classToEdit}) {
    return navigatorKey.currentState!.pushNamed(
      RouteNames.createClass,
      arguments: classToEdit,
    );
  }

  /// Navigate to class details screen
  /// Returns result (true if class was modified/deleted/left)
  static Future<dynamic> toClassDetails(ClassModel classModel) {
    return navigatorKey.currentState!.pushNamed(
      RouteNames.classDetails,
      arguments: classModel,
    );
  }

  // ============ Profile Navigation ============

  /// Navigate to profile screen
  static Future<void> toProfile() {
    return navigatorKey.currentState!.pushNamed(RouteNames.profile);
  }

  /// Navigate to edit profile screen
  static Future<dynamic> toEditProfile() {
    return navigatorKey.currentState!.pushNamed(RouteNames.editProfile);
  }

  /// Navigate to change password screen
  static Future<void> toChangePassword() {
    return navigatorKey.currentState!.pushNamed(RouteNames.changePassword);
  }

  // ============ Leaderboard Navigation ============

  /// Navigate to leaderboard screen
  static Future<void> toLeaderboard() {
    return navigatorKey.currentState!.pushNamed(RouteNames.leaderboard);
  }

  // ============ Admin Navigation ============

  /// Navigate to admin dashboard screen (Admin only)
  static Future<void> toAdminDashboard() {
    return navigatorKey.currentState!.pushNamed(RouteNames.adminDashboard);
  }

  // ============ Generic Navigation Methods ============

  /// Pop current screen
  static void pop<T>([T? result]) {
    navigatorKey.currentState!.pop(result);
  }

  /// Pop until a specific route
  static void popUntil(String routeName) {
    navigatorKey.currentState!.popUntil(
      (route) => route.settings.name == routeName,
    );
  }

  /// Push replacement (replace current screen)
  static Future<void> pushReplacement(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushReplacementNamed(
      routeName,
      arguments: arguments,
    );
  }

  /// Push and remove until (clear stack until condition)
  static Future<void> pushAndRemoveUntil(
    String routeName, {
    Object? arguments,
    bool Function(Route<dynamic>)? predicate,
  }) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      predicate ?? (route) => false,
      arguments: arguments,
    );
  }

  /// Check if can pop
  static bool canPop() {
    return navigatorKey.currentState?.canPop() ?? false;
  }
}
