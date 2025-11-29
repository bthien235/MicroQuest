import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/screens/main_screen.dart';
import 'package:microquest/screens/welcome/onboarding_page.dart';
import 'package:microquest/providers/auth_provider.dart';

/// Wrapper để kiểm tra trạng thái authentication
/// Nếu user đã đăng nhập -> MainScreen
/// Nếu chưa đăng nhập -> OnboardingPage
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Initialize AuthProvider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Đang loading
        if (authProvider.isLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFF0A1628),
            body: Center(child: CircularProgressIndicator(color: Colors.blue)),
          );
        }

        // Đã đăng nhập
        if (authProvider.isAuthenticated) {
          return const MainScreen();
        }

        // Chưa đăng nhập
        return const OnboardingPage();
      },
    );
  }
}
