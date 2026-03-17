import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:microquest/core/helpers/language_detector.dart';

/// Service quản lý Text-to-Speech
class TtsService {
  late FlutterTts _flutterTts;
  bool _isInitialized = false;
  bool _isReady = false;
  bool _isAvailable = false;
  bool _isSpeaking = false;
  bool _isProcessing = false;
  
  List<dynamic> _availableLanguages = [];
  List<dynamic> _availableVoices = [];
  String _currentLanguage = 'en-US';

  // Stream controllers để notify state changes
  final _isSpeakingController = StreamController<bool>.broadcast();
  final _isAvailableController = StreamController<bool>.broadcast();

  /// Stream để lắng nghe trạng thái đang phát âm
  Stream<bool> get isSpeakingStream => _isSpeakingController.stream;

  /// Stream để lắng nghe trạng thái TTS có sẵn
  Stream<bool> get isAvailableStream => _isAvailableController.stream;

  /// Getter cho trạng thái hiện tại
  bool get isSpeaking => _isSpeaking;
  bool get isAvailable => _isAvailable;
  bool get isReady => _isReady;
  bool get isProcessing => _isProcessing;

  /// Khởi tạo TTS service
  Future<void> initialize() async {
    if (_isInitialized) return;

    _flutterTts = FlutterTts();

    try {
      // Đợi TTS engine khởi tạo xong (quan trọng cho Android)
      if (!kIsWeb) {
        // Android cần đợi engine bind xong
        await _flutterTts.awaitSpeakCompletion(true);
        // Đợi engine sẵn sàng (lâu hơn sau khi cài TTS)
        await Future.delayed(const Duration(milliseconds: 1500));
      } else {
        // Web cần đợi voices load
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // Thử lấy languages với retry nhiều lần hơn
      for (int i = 0; i < 6; i++) {
        try {
          _availableLanguages = await _flutterTts.getLanguages ?? [];
          if (_availableLanguages.isNotEmpty) break;
        } catch (e) {
          // Silent fail
        }
        await Future.delayed(const Duration(milliseconds: 800));
      }

      // Thử lấy voices với retry nhiều lần hơn
      for (int i = 0; i < 6; i++) {
        try {
          _availableVoices = await _flutterTts.getVoices ?? [];
          if (_availableVoices.isNotEmpty) break;
        } catch (e) {
          // Silent fail
        }
        await Future.delayed(const Duration(milliseconds: 800));
      }

      // Cấu hình TTS mặc định
      await _flutterTts.setSpeechRate(kIsWeb ? 0.9 : 0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Kiểm tra TTS có sẵn không
      _isAvailable = _availableLanguages.isNotEmpty || _availableVoices.isNotEmpty;

      // Nếu không có languages/voices, thử test bằng cách speak
      if (!_isAvailable && !kIsWeb) {
        try {
          await _flutterTts.setLanguage('en-US');
          final testResult = await _flutterTts.speak('test');
          await Future.delayed(const Duration(milliseconds: 100));
          await _flutterTts.stop();
          if (testResult == 1) {
            _isAvailable = true;
          }
        } catch (e) {
          // Silent fail
        }
      }

      // Set ngôn ngữ mặc định
      if (_isAvailable) {
        try {
          await _flutterTts.setLanguage('en-US');
        } catch (e) {
          // Silent fail
        }
      }

      _isReady = true;
      _isInitialized = true;

      // Lắng nghe sự kiện
      _setupEventHandlers();

      // Notify listeners
      _isAvailableController.add(_isAvailable);
    } catch (e) {
      _isReady = false;
      _isAvailable = false;
      _isAvailableController.add(false);
    }
  }

  /// Setup event handlers
  void _setupEventHandlers() {
    _flutterTts.setStartHandler(() {
      _isSpeaking = true;
      _isProcessing = false;
      _isSpeakingController.add(_isSpeaking);
    });

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      _isProcessing = false;
      _isSpeakingController.add(_isSpeaking);
    });

    _flutterTts.setCancelHandler(() {
      _isSpeaking = false;
      _isProcessing = false;
      _isSpeakingController.add(_isSpeaking);
    });

    _flutterTts.setErrorHandler((msg) {
      _isSpeaking = false;
      _isProcessing = false;
      _isSpeakingController.add(_isSpeaking);
      // Bỏ qua lỗi thường gặp
      final msgStr = msg.toString().toLowerCase();
      if (msgStr.contains('interrupted') || msgStr.contains('not bound')) {
        return;
      }
    });
  }

  /// Tìm voice phù hợp với ngôn ngữ
  Map<String, String>? _findVoiceForLanguage(String languageCode) {
    if (_availableVoices.isEmpty) return null;

    final langPrefix = languageCode.split('-')[0].toLowerCase();
    Map<String, String>? bestVoice;

    for (var voice in _availableVoices) {
      if (voice is! Map) continue;

      final voiceMap = Map<String, String>.from(
        voice.map((k, v) => MapEntry(k.toString(), v.toString())),
      );

      final locale = (voiceMap['locale'] ?? '').toLowerCase();
      final name = (voiceMap['name'] ?? '').toLowerCase();

      // Ưu tiên match chính xác locale
      if (locale == languageCode.toLowerCase() ||
          locale.replaceAll('_', '-') == languageCode.toLowerCase()) {
        // Ưu tiên voice nữ hoặc Google/Microsoft
        if (name.contains('female') ||
            name.contains('google') ||
            name.contains('microsoft')) {
          return voiceMap;
        }
        bestVoice ??= voiceMap;
      }
      // Match theo prefix
      else if (locale.startsWith(langPrefix) ||
          locale.startsWith('${langPrefix}_') ||
          locale.startsWith('${langPrefix}-')) {
        bestVoice ??= voiceMap;
      }
    }

    return bestVoice;
  }

  /// Set ngôn ngữ cho TTS
  Future<void> _setLanguage(String languageCode) async {
    try {
      final langPrefix = languageCode.split('-')[0].toLowerCase();

      // Bước 1: Tìm và set voice phù hợp (quan trọng cho web)
      final voice = _findVoiceForLanguage(languageCode);
      if (voice != null) {
        final voiceName = voice['name'];
        final voiceLocale = voice['locale'];

        if (voiceName != null && voiceLocale != null) {
          await _flutterTts.setVoice({'name': voiceName, 'locale': voiceLocale});
          _currentLanguage = voiceLocale;
          return;
        }
      }

      // Bước 2: Fallback - chỉ set language nếu không tìm được voice
      if (_availableLanguages.isEmpty) {
        await _flutterTts.setLanguage(languageCode);
        _currentLanguage = languageCode;
        return;
      }

      // Tìm ngôn ngữ phù hợp nhất
      String? bestMatch;

      for (var lang in _availableLanguages) {
        final langStr = lang.toString().toLowerCase();

        // Ưu tiên match chính xác
        if (langStr == languageCode.toLowerCase() ||
            langStr.replaceAll('_', '-') == languageCode.toLowerCase()) {
          bestMatch = lang.toString();
          break;
        }

        // Match theo prefix (ví dụ: vi, en, ja)
        if (langStr.startsWith(langPrefix) ||
            langStr.startsWith('${langPrefix}_') ||
            langStr.startsWith('${langPrefix}-')) {
          bestMatch ??= lang.toString();
        }
      }

      final targetLang = bestMatch ?? languageCode;

      if (targetLang != _currentLanguage) {
        await _flutterTts.setLanguage(targetLang);
        _currentLanguage = targetLang;
      }
    } catch (e) {
      // Silent fail
    }
  }

  /// Phát âm văn bản với tự động phát hiện ngôn ngữ
  Future<void> speak(String text) async {
    // Tránh gọi nhiều lần liên tục
    if (_isProcessing) return;

    // Kiểm tra TTS có sẵn không
    if (!_isAvailable) {
      throw TtsNotAvailableException();
    }

    // Đợi TTS sẵn sàng
    if (!_isReady) {
      return;
    }

    try {
      if (_isSpeaking) {
        // Dừng phát âm hiện tại
        _isProcessing = true;
        await _flutterTts.stop();
        // Đợi một chút để TTS dừng hoàn toàn
        await Future.delayed(const Duration(milliseconds: 150));
        _isSpeaking = false;
        _isProcessing = false;
        _isSpeakingController.add(_isSpeaking);
        return;
      }

      _isProcessing = true;

      // Tự động phát hiện và set ngôn ngữ
      final detectedLanguage = LanguageDetector.detectLanguage(text);

      // Set ngôn ngữ/voice phù hợp
      await _setLanguage(detectedLanguage);

      // Đợi một chút sau khi set language (quan trọng cho web)
      if (kIsWeb) {
        await Future.delayed(const Duration(milliseconds: 50));
      }

      // Phát âm văn bản
      await _flutterTts.speak(text);
    } catch (e) {
      // Silent fail
      _isSpeaking = false;
      _isProcessing = false;
      _isSpeakingController.add(_isSpeaking);
    }
  }

  /// Dừng phát âm
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
      _isProcessing = false;
      _isSpeakingController.add(_isSpeaking);
    } catch (e) {
      // Silent fail
    }
  }

  /// Dispose service
  void dispose() {
    _flutterTts.stop();
    _isSpeakingController.close();
    _isAvailableController.close();
  }
}

/// Exception khi TTS không khả dụng
class TtsNotAvailableException implements Exception {
  final String message = 'TTS chưa khả dụng. Vui lòng cài Google TTS.';
}
