import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:microquest/firebase_options.dart';
import 'package:microquest/routes/app_router.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/mission_provider.dart';
import 'package:microquest/providers/level_provider.dart';
import 'package:microquest/providers/test_room_provider.dart';
import 'package:microquest/providers/match_room_provider.dart';
import 'package:microquest/api/auth_api.dart';
import 'package:microquest/repositories/auth_repository.dart';
import 'package:microquest/api/lesson_api.dart';
import 'package:microquest/repositories/lesson_repository.dart';
import 'package:microquest/api/user_api.dart';
import 'package:microquest/repositories/user_repository.dart';
import 'package:microquest/api/class_api.dart';
import 'package:microquest/repositories/class_repository.dart';
import 'package:microquest/api/gemini_api.dart';
import 'package:microquest/repositories/ai_suggestion_repository.dart';
import 'package:microquest/providers/ai_suggestion_provider.dart';
import 'package:microquest/providers/leaderboard_provider.dart';
import 'package:microquest/core/config/app_config.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Sử dụng URL strategy không có hash (#) cho web
  // Tạm thời comment để dùng hash routing
  // if (kIsWeb) {
  //   usePathUrlStrategy();
  // }

  // Initialize app configuration (load .env)
  try {
    await AppConfig.initialize();
  } catch (e) {
    debugPrint('AppConfig initialization error: $e');
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  runApp(
    DevicePreview(
      enabled: !kReleaseMode, // Chỉ bật ở chế độ debug
      builder: (context) => const MyApp(),
    ),
  );
}

//   runApp(const MyApp());
// }

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth Provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthRepository(AuthApi())),
        ),

        // Lesson Provider
        ChangeNotifierProvider(
          create: (_) => LessonProvider(
            LessonRepository(LessonApi()),
            UserRepository(UserApi()),
          ),
        ),

        // User Provider
        ChangeNotifierProvider(
          create: (_) => UserProvider(UserRepository(UserApi())),
        ),

        // Class Provider
        ChangeNotifierProvider(
          create: (_) => ClassProvider(
            ClassRepository(ClassApi()),
            LessonRepository(LessonApi()),
          ),
        ),

        // Mission Provider
        ChangeNotifierProvider(
          create: (_) => MissionProvider(),
        ),

        // Level Provider
        ChangeNotifierProvider(
          create: (_) => LevelProvider(),
        ),

        // Test Room Provider
        ChangeNotifierProvider(
          create: (_) => TestRoomProvider(),
        ),

        // Match Room Provider
        ChangeNotifierProvider(
          create: (_) => MatchRoomProvider(),
        ),

        // AI Suggestion Provider
        ChangeNotifierProvider(
          create: (_) => AISuggestionProvider(
            AISuggestionRepository(
              geminiApi: GeminiApi(apiKey: AppConfig.geminiApiKey),
              lessonApi: LessonApi(),
            ),
          ),
        ),

        // Leaderboard Provider
        ChangeNotifierProvider(
          create: (_) => LeaderboardProvider(UserRepository(UserApi())),
        ),
      ],
      child: MaterialApp(
        navigatorKey: NavigationService.navigatorKey,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        title: 'MicroQuest',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        initialRoute: '/',
        onGenerateRoute: AppRouter.generateRoute,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
