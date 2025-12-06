/// Centralized route name constants
/// All route names used in the app are defined here
class RouteNames {
  // Private constructor to prevent instantiation
  RouteNames._();

  // ============ Auth & Onboarding Routes ============
  static const String root = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';

  // ============ Main Routes ============
  static const String home = '/home';

  // ============ Mission Routes ============
  static const String mission = '/mission';

  // ============ Learning Routes ============
  static const String learningModes = '/learning-modes';
  static const String flashcardLearning = '/flashcard-learning';
  static const String quizLearning = '/quiz-learning';
  static const String testRoom = '/test-room';
  static const String testQuestion = '/test-question';
  static const String testResult = '/test-result';

  // ============ Library Routes ============
  static const String createStudySet = '/create-studyset';
  static const String createClass = '/create-class';
  static const String classDetails = '/class-details';

  // ============ Profile Routes ============
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';

  // ============ Leaderboard Routes ============
  static const String leaderboard = '/leaderboard';

  // ============ Admin Routes ============
  static const String adminDashboard = '/admin';
}
