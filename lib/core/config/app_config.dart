import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application configuration
/// Contains API keys and other configuration values
///
/// IMPORTANT: Store sensitive keys in .env file (not committed to git)
/// Copy .env.example to .env and add your actual API keys
class AppConfig {
  /// Gemini API key for AI features
  /// Get your API key from: https://makersuite.google.com/app/apikey
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  /// Check if Gemini API is configured
  static bool get isGeminiConfigured => geminiApiKey.isNotEmpty;

  /// Initialize app configuration
  /// Call this in main() before runApp()
  static Future<void> initialize() async {
    await dotenv.load(fileName: '.env');
  }
}
