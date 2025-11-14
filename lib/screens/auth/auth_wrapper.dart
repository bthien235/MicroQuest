import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:microquest/screens/main_screen.dart';
import 'package:microquest/screens/welcome/onboarding_page.dart';

/// Wrapper để kiểm tra trạng thái authentication
/// Nếu user đã đăng nhập -> MainScreen
/// Nếu chưa đăng nhập -> OnboardingPage
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Đang loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0A1628),
            body: Center(
              child: CircularProgressIndicator(
                color: Colors.blue,
              ),
            ),
          );
        }

        // Đã đăng nhập
        if (snapshot.hasData) {
          return const MainScreen();
        }

        // Chưa đăng nhập
        return const OnboardingPage();
      },
    );
  }
}
