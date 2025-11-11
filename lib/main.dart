import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:microquest/routes/app_router.dart';
import 'package:microquest/screens/main_screen.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode, // Chỉ bật ở chế độ debug
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      title: 'MicroQuest',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MainScreen(),
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
