import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// Màn hình học flashcard với spaced repetition
/// - Vuốt phải / Đã nhớ: ghi nhận đã thuộc, tăng progress
/// - Vuốt trái / Chưa nhớ: lặp lại thẻ cho đến khi nhớ
/// - Hỗ trợ Text-to-Speech và hiển thị hình ảnh
class FlashcardLearningScreen extends StatefulWidget {
  final LessonModel lesson;
  final List<CardModel> cards;

  const FlashcardLearningScreen({
    super.key,
    required this.lesson,
    required this.cards,
  });

  @override
  State<FlashcardLearningScreen> createState() =>
      _FlashcardLearningScreenState();
}

class _FlashcardLearningScreenState extends State<FlashcardLearningScreen>
    with TickerProviderStateMixin {
  // Flip animation
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  // Swipe animation
  late AnimationController _swipeController;
  late Animation<Offset> _swipeAnimation;

  // Text-to-Speech
  late FlutterTts _flutterTts;
  bool _isSpeaking = false;
  bool _isProcessing = false; // Tránh gọi nhiều lần liên tục
  bool _ttsReady = false;
  bool _ttsAvailable = false; // TTS có sẵn trên thiết bị không
  List<dynamic> _availableLanguages = [];
  List<dynamic> _availableVoices = [];
  String _currentLanguage = 'en-US';

  // State variables
  bool _showBack = false;
  double _dragOffset = 0;
  SwipeDirection? _swipeDirection;

  // Spaced repetition queue
  late List<CardModel> _cardQueue;
  int _masteredCount = 0;
  int _totalUniqueCards = 0;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeCardQueue();
    _initializeTts();
  }

  void _initializeAnimations() {
    // Flip animation controller
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );

    // Swipe animation controller
    _swipeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _swipeAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _swipeController,
      curve: Curves.easeOut,
    ));
  }

  void _initializeCardQueue() {
    // Tạo queue từ danh sách thẻ ban đầu
    _cardQueue = List<CardModel>.from(widget.cards);
    _totalUniqueCards = widget.cards.length;
    _masteredCount = 0;
  }

  /// Khởi tạo Text-to-Speech
  Future<void> _initializeTts() async {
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
      _ttsAvailable = _availableLanguages.isNotEmpty || _availableVoices.isNotEmpty;

      // Nếu không có languages/voices, thử test bằng cách speak
      if (!_ttsAvailable && !kIsWeb) {
        try {
          await _flutterTts.setLanguage('en-US');
          final testResult = await _flutterTts.speak('test');
          await Future.delayed(const Duration(milliseconds: 100));
          await _flutterTts.stop();
          if (testResult == 1) {
            _ttsAvailable = true;
          }
        } catch (e) {
          // Silent fail
        }
      }

      // Set ngôn ngữ mặc định
      if (_ttsAvailable) {
        try {
          await _flutterTts.setLanguage('en-US');
        } catch (e) {
          // Silent fail
        }
      }

      _ttsReady = true;

      // Lắng nghe sự kiện
      _flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() {
            _isSpeaking = true;
            _isProcessing = false;
          });
        }
      });

      _flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            _isSpeaking = false;
            _isProcessing = false;
          });
        }
      });

      _flutterTts.setCancelHandler(() {
        if (mounted) {
          setState(() {
            _isSpeaking = false;
            _isProcessing = false;
          });
        }
      });

      _flutterTts.setErrorHandler((msg) {
        if (mounted) {
          setState(() {
            _isSpeaking = false;
            _isProcessing = false;
          });
        }
        // Bỏ qua lỗi thường gặp
        final msgStr = msg.toString().toLowerCase();
        if (msgStr.contains('interrupted') || msgStr.contains('not bound')) {
          return;
        }
      });
    } catch (e) {
      _ttsReady = false;
    }
  }

  /// Phát hiện ngôn ngữ từ văn bản
  String _detectLanguage(String text) {
    // Kiểm tra từng ký tự để xác định ngôn ngữ
    int vietnameseCount = 0;
    int japaneseCount = 0;
    int chineseCount = 0;
    int koreanCount = 0;
    int thaiCount = 0;
    int arabicCount = 0;
    int cyrillicCount = 0;

    for (int i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);

      // Tiếng Việt (Latin mở rộng với dấu)
      if (_isVietnameseChar(code)) {
        vietnameseCount++;
      }
      // Tiếng Nhật (Hiragana, Katakana, Kanji)
      else if ((code >= 0x3040 && code <= 0x309F) || // Hiragana
          (code >= 0x30A0 && code <= 0x30FF) || // Katakana
          (code >= 0x4E00 && code <= 0x9FFF)) {
        // Kanji/CJK
        japaneseCount++;
      }
      // Tiếng Trung (chỉ CJK, không có Hiragana/Katakana)
      else if (code >= 0x4E00 && code <= 0x9FFF) {
        chineseCount++;
      }
      // Tiếng Hàn (Hangul)
      else if ((code >= 0xAC00 && code <= 0xD7AF) ||
          (code >= 0x1100 && code <= 0x11FF)) {
        koreanCount++;
      }
      // Tiếng Thái
      else if (code >= 0x0E00 && code <= 0x0E7F) {
        thaiCount++;
      }
      // Tiếng Ả Rập
      else if (code >= 0x0600 && code <= 0x06FF) {
        arabicCount++;
      }
      // Tiếng Nga (Cyrillic)
      else if (code >= 0x0400 && code <= 0x04FF) {
        cyrillicCount++;
      }
    }

    // Xác định ngôn ngữ dựa trên số lượng ký tự
    if (vietnameseCount > 0) return 'vi-VN';
    if (japaneseCount > chineseCount && japaneseCount > 0) return 'ja-JP';
    if (chineseCount > japaneseCount && chineseCount > 0) return 'zh-CN';
    if (koreanCount > 0) return 'ko-KR';
    if (thaiCount > 0) return 'th-TH';
    if (arabicCount > 0) return 'ar-SA';
    if (cyrillicCount > 0) return 'ru-RU';

    // Mặc định là tiếng Anh
    return 'en-US';
  }

  /// Kiểm tra ký tự tiếng Việt
  bool _isVietnameseChar(int code) {
    // Các ký tự tiếng Việt đặc trưng
    const vietnameseChars = [
      // Chữ cái có dấu
      0x00C0, 0x00C1, 0x00C2, 0x00C3, 0x00C8, 0x00C9, 0x00CA, // À Á Â Ã È É Ê
      0x00CC, 0x00CD, 0x00D2, 0x00D3, 0x00D4, 0x00D5, 0x00D9, // Ì Í Ò Ó Ô Õ Ù
      0x00DA, 0x00DD, // Ú Ý
      0x00E0, 0x00E1, 0x00E2, 0x00E3, 0x00E8, 0x00E9, 0x00EA, // à á â ã è é ê
      0x00EC, 0x00ED, 0x00F2, 0x00F3, 0x00F4, 0x00F5, 0x00F9, // ì í ò ó ô õ ù
      0x00FA, 0x00FD, // ú ý
      // Ă, Đ, Ơ, Ư và các biến thể
      0x0102, 0x0103, // Ă ă
      0x0110, 0x0111, // Đ đ
      0x01A0, 0x01A1, // Ơ ơ
      0x01AF, 0x01B0, // Ư ư
      // Các dấu thanh kết hợp
      0x1EA0, 0x1EA1, 0x1EA2, 0x1EA3, 0x1EA4, 0x1EA5, 0x1EA6, 0x1EA7,
      0x1EA8, 0x1EA9, 0x1EAA, 0x1EAB, 0x1EAC, 0x1EAD, 0x1EAE, 0x1EAF,
      0x1EB0, 0x1EB1, 0x1EB2, 0x1EB3, 0x1EB4, 0x1EB5, 0x1EB6, 0x1EB7,
      0x1EB8, 0x1EB9, 0x1EBA, 0x1EBB, 0x1EBC, 0x1EBD, 0x1EBE, 0x1EBF,
      0x1EC0, 0x1EC1, 0x1EC2, 0x1EC3, 0x1EC4, 0x1EC5, 0x1EC6, 0x1EC7,
      0x1EC8, 0x1EC9, 0x1ECA, 0x1ECB, 0x1ECC, 0x1ECD, 0x1ECE, 0x1ECF,
      0x1ED0, 0x1ED1, 0x1ED2, 0x1ED3, 0x1ED4, 0x1ED5, 0x1ED6, 0x1ED7,
      0x1ED8, 0x1ED9, 0x1EDA, 0x1EDB, 0x1EDC, 0x1EDD, 0x1EDE, 0x1EDF,
      0x1EE0, 0x1EE1, 0x1EE2, 0x1EE3, 0x1EE4, 0x1EE5, 0x1EE6, 0x1EE7,
      0x1EE8, 0x1EE9, 0x1EEA, 0x1EEB, 0x1EEC, 0x1EED, 0x1EEE, 0x1EEF,
      0x1EF0, 0x1EF1, 0x1EF2, 0x1EF3, 0x1EF4, 0x1EF5, 0x1EF6, 0x1EF7,
      0x1EF8, 0x1EF9,
    ];
    return vietnameseChars.contains(code);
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

  /// Kiểm tra và set ngôn ngữ + voice TTS
  Future<void> _setTtsLanguage(String languageCode) async {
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

  /// Mở Play Store để cài Google TTS
  Future<void> _openPlayStoreForTts() async {
    // Package ID của Google Text-to-Speech
    const packageName = 'com.google.android.tts';
    
    // URL Play Store
    final playStoreUrl = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );
    
    // URL market:// (mở trực tiếp Play Store app nếu có)
    final marketUrl = Uri.parse('market://details?id=$packageName');

    try {
      // Thử mở Play Store app trước
      if (await canLaunchUrl(marketUrl)) {
        await launchUrl(marketUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(playStoreUrl)) {
        // Fallback: mở web Play Store
        await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không thể mở Play Store. Vui lòng cài thủ công.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể mở Play Store'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Hiển thị thông báo TTS không khả dụng
  void _showTtsUnavailableMessage() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.volume_off, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'TTS chưa khả dụng. Vui lòng cài Google TTS.',
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.warning,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: 'Cài đặt',
          textColor: Colors.white,
          onPressed: _openPlayStoreForTts,
        ),
      ),
    );
  }

  /// Phát âm văn bản với tự động phát hiện ngôn ngữ
  Future<void> _speak(String text) async {
    // Tránh gọi nhiều lần liên tục
    if (_isProcessing) return;

    // Kiểm tra TTS có sẵn không
    if (!_ttsAvailable) {
      _showTtsUnavailableMessage();
      return;
    }

    // Đợi TTS sẵn sàng
    if (!_ttsReady) {
      return;
    }

    try {
      if (_isSpeaking) {
        // Dừng phát âm hiện tại
        setState(() => _isProcessing = true);
        await _flutterTts.stop();
        // Đợi một chút để TTS dừng hoàn toàn
        await Future.delayed(const Duration(milliseconds: 150));
        if (mounted) {
          setState(() {
            _isSpeaking = false;
            _isProcessing = false;
          });
        }
        return;
      }

      setState(() => _isProcessing = true);

      // Tự động phát hiện và set ngôn ngữ
      final detectedLanguage = _detectLanguage(text);

      // Set ngôn ngữ/voice phù hợp
      await _setTtsLanguage(detectedLanguage);

      // Đợi một chút sau khi set language (quan trọng cho web)
      if (kIsWeb) {
        await Future.delayed(const Duration(milliseconds: 50));
      }

      // Phát âm văn bản
      await _flutterTts.speak(text);
    } catch (e) {
      // Silent fail
      if (mounted) {
        setState(() {
          _isSpeaking = false;
          _isProcessing = false;
        });
      }
    }
  }

  /// Phát âm thẻ hiện tại
  Future<void> _speakCurrentCard() async {
    if (_currentCard == null) return;

    final textToSpeak = _showBack ? _currentCard!.back : _currentCard!.front;
    await _speak(textToSpeak);
  }

  @override
  void dispose() {
    _flipController.dispose();
    _swipeController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  // Getter cho thẻ hiện tại
  CardModel? get _currentCard =>
      _cardQueue.isNotEmpty ? _cardQueue.first : null;

  // Getter cho tiến độ (0.0 - 1.0)
  double get _progress =>
      _totalUniqueCards > 0 ? _masteredCount / _totalUniqueCards : 0;

  // Getter cho phần trăm tiến độ
  int get _progressPercent => (_progress * 100).toInt();

  // Kiểm tra thẻ có hình ảnh không
  bool get _hasImage =>
      _currentCard?.imageURL != null && _currentCard!.imageURL!.isNotEmpty;

  /// Lật thẻ (xem mặt trước/sau)
  void _flipCard() {
    if (_showBack) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() {
      _showBack = !_showBack;
    });
  }

  /// Đánh dấu thẻ đã nhớ - tăng progress
  void _markAsRemembered() {
    if (_currentCard == null) return;

    // Dừng TTS nếu đang phát
    _flutterTts.stop();

    setState(() {
      _masteredCount++;
      _cardQueue.removeAt(0);
    });

    _resetCardState();
    _checkCompletion();
  }

  /// Đánh dấu thẻ chưa nhớ - đưa về cuối queue
  void _markAsNotRemembered() {
    if (_currentCard == null) return;

    // Dừng TTS nếu đang phát
    _flutterTts.stop();

    final currentCard = _cardQueue.removeAt(0);

    setState(() {
      // Đưa thẻ về cuối queue để lặp lại
      _cardQueue.add(currentCard);
    });

    _resetCardState();
  }

  /// Reset trạng thái thẻ sau khi chuyển
  void _resetCardState() {
    if (_showBack) {
      _flipController.reset();
      _showBack = false;
    }
    _dragOffset = 0;
    _swipeDirection = null;
    _isSpeaking = false;
    _isProcessing = false;
  }

  /// Kiểm tra hoàn thành bài học
  void _checkCompletion() {
    if (_cardQueue.isEmpty) {
      _showCompletionDialog();
    }
  }

  /// Hiển thị dialog hoàn thành
  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        title: const Row(
          children: [
            Icon(Icons.celebration, color: AppColors.success, size: 32),
            SizedBox(width: AppDimensions.spaceSmall),
            Text('Hoàn thành!', style: AppTextStyles.heading2),
          ],
        ),
        content: Text(
          'Bạn đã học thuộc tất cả $_totalUniqueCards thẻ!',
          style: AppTextStyles.body1,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _restartLearning();
            },
            child:
                const Text('Học lại', style: TextStyle(color: AppColors.primary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              NavigationService.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
            ),
            child: const Text('Hoàn tất'),
          ),
        ],
      ),
    );
  }

  /// Học lại từ đầu
  void _restartLearning() {
    setState(() {
      _initializeCardQueue();
      _resetCardState();
    });
  }

  /// Xử lý bắt đầu kéo
  void _onDragStart(DragStartDetails details) {
    _swipeController.reset();
  }

  /// Xử lý khi đang kéo
  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dx;

      // Xác định hướng vuốt dựa trên offset
      if (_dragOffset > 20) {
        _swipeDirection = SwipeDirection.right;
      } else if (_dragOffset < -20) {
        _swipeDirection = SwipeDirection.left;
      } else {
        _swipeDirection = null;
      }
    });
  }

  /// Xử lý kết thúc kéo
  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dx;
    final screenWidth = MediaQuery.of(context).size.width;
    final threshold = screenWidth * 0.25;

    if (_dragOffset.abs() > threshold || velocity.abs() > 500) {
      // Vuốt đủ xa hoặc đủ nhanh
      if (_dragOffset > 0 || velocity > 500) {
        _animateSwipeOut(SwipeDirection.right);
      } else {
        _animateSwipeOut(SwipeDirection.left);
      }
    } else {
      // Trở về vị trí ban đầu
      _animateSnapBack();
    }
  }

  /// Animation vuốt ra ngoài màn hình
  void _animateSwipeOut(SwipeDirection direction) {
    final screenWidth = MediaQuery.of(context).size.width;
    final endOffset = direction == SwipeDirection.right
        ? Offset(screenWidth * 1.5, 0)
        : Offset(-screenWidth * 1.5, 0);

    _swipeAnimation = Tween<Offset>(
      begin: Offset(_dragOffset, 0),
      end: endOffset,
    ).animate(CurvedAnimation(
      parent: _swipeController,
      curve: Curves.easeOut,
    ));

    _swipeController.forward().then((_) {
      if (direction == SwipeDirection.right) {
        _markAsRemembered();
      } else {
        _markAsNotRemembered();
      }
      _swipeController.reset();
    });
  }

  /// Animation quay về vị trí ban đầu
  void _animateSnapBack() {
    _swipeAnimation = Tween<Offset>(
      begin: Offset(_dragOffset, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _swipeController,
      curve: Curves.easeOut,
    ));

    _swipeController.forward().then((_) {
      setState(() {
        _dragOffset = 0;
        _swipeDirection = null;
      });
      _swipeController.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const AppScaffold(
        title: 'Thẻ ghi nhớ',
        showBackButton: true,
        body: EmptyStateView(
          icon: Icons.style,
          message: 'Không có thẻ nào',
        ),
      );
    }

    return AppScaffold(
      title: 'Thẻ ghi nhớ',
      showBackButton: true,
      onBack: () {
        _flutterTts.stop();
        NavigationService.pop();
      },
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
          onPressed: _restartLearning,
          tooltip: 'Học lại',
        ),
      ],
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Điều chỉnh spacing dựa trên chiều cao màn hình
            final isSmallScreen = constraints.maxHeight < 600;
            final spacing = isSmallScreen 
                ? AppDimensions.spaceSmall 
                : AppDimensions.spaceLarge;

            return Column(
              children: [
                _buildProgressSection(),
                SizedBox(height: isSmallScreen ? 8 : AppDimensions.spaceLarge),
                if (!isSmallScreen) _buildHintText(),
                SizedBox(height: isSmallScreen ? 8 : AppDimensions.spaceLarge),
                _buildFlashcardSection(),
                SizedBox(height: spacing),
                _buildActionButtons(),
                SizedBox(height: isSmallScreen ? 8 : AppDimensions.spaceLarge),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Widget thanh tiến độ
  Widget _buildProgressSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceLarge,
        vertical: AppDimensions.spaceXSmall,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_masteredCount / $_totalUniqueCards',
                style: AppTextStyles.caption,
              ),
              Text(
                '$_progressPercent%',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            child: LinearProgressIndicator(
              value: _progress,
              backgroundColor: AppColors.cardBackground,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.success),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  /// Widget gợi ý thao tác
  Widget _buildHintText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceLarge),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMedium,
          vertical: AppDimensions.paddingSmall,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: AppDimensions.borderThin,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _showBack ? Icons.touch_app : Icons.swipe,
              color: AppColors.primaryLight,
              size: AppDimensions.iconMedium,
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
            Text(
              _showBack
                  ? 'Vuốt trái/phải hoặc nhấn nút bên dưới'
                  : 'Nhấn thẻ để xem nghĩa',
              style: AppTextStyles.body3.copyWith(
                color: AppColors.primaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget vùng flashcard
  Widget _buildFlashcardSection() {
    if (_currentCard == null) {
      return const Expanded(
        child: Center(
          child: Text('Hoàn thành!', style: AppTextStyles.heading2),
        ),
      );
    }

    return Expanded(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: AppDimensions.spaceLarge),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Swipe indicators
            _buildSwipeIndicators(),
            // Flashcard với gesture
            GestureDetector(
              onTap: _flipCard,
              onHorizontalDragStart: _onDragStart,
              onHorizontalDragUpdate: _onDragUpdate,
              onHorizontalDragEnd: _onDragEnd,
              child: AnimatedBuilder(
                animation:
                    Listenable.merge([_swipeController, _flipAnimation]),
                builder: (context, child) {
                  // Tính toán offset
                  final offset = _swipeController.isAnimating
                      ? _swipeAnimation.value.dx
                      : _dragOffset;

                  // Tính góc xoay dựa trên offset
                  final rotationAngle = offset / 1000;

                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..translate(offset, 0)
                      ..rotateZ(rotationAngle),
                    child: _buildFlipCard(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget hiển thị indicator khi vuốt
  Widget _buildSwipeIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Indicator bên trái (chưa nhớ)
        AnimatedOpacity(
          opacity: _swipeDirection == SwipeDirection.left ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.close,
              color: AppColors.error,
              size: AppDimensions.iconLarge,
            ),
          ),
        ),
        // Indicator bên phải (đã nhớ)
        AnimatedOpacity(
          opacity: _swipeDirection == SwipeDirection.right ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: AppColors.success,
              size: AppDimensions.iconLarge,
            ),
          ),
        ),
      ],
    );
  }

  /// Widget thẻ lật 3D
  Widget _buildFlipCard() {
    final angle = _flipAnimation.value * math.pi;
    final isFront = angle < math.pi / 2;

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // Perspective
        ..rotateY(angle),
      child: isFront
          ? _buildCardFace(
              text: _currentCard!.front,
              label: 'Từ vựng',
              gradientColors: [
                AppColors.gradientBlueStart,
                AppColors.gradientBlueEnd,
              ],
              shadowColor: AppColors.primary,
              showImage: true, // Hiển thị ảnh ở mặt trước
            )
          : Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..rotateY(math.pi),
              child: _buildCardFace(
                text: _currentCard!.back,
                label: 'Nghĩa',
                gradientColors: [
                  Colors.purple.shade700,
                  Colors.purple.shade500,
                ],
                shadowColor: Colors.purple,
                showImage: false, // Không hiển thị ảnh ở mặt sau
              ),
            ),
    );
  }

  /// Widget mặt thẻ (có hỗ trợ hình ảnh)
  Widget _buildCardFace({
    required String text,
    required String label,
    required List<Color> gradientColors,
    required Color shadowColor,
    bool showImage = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Nội dung chính
          Center(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Hiển thị hình ảnh nếu có
                  if (showImage && _hasImage) ...[
                    _buildCardImage(),
                    const SizedBox(height: AppDimensions.paddingMedium),
                  ],
                  // Hiển thị text
                  Text(
                    text,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: _hasImage && showImage ? 28 : 36,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: _hasImage && showImage ? 2 : 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppDimensions.paddingMedium),
                  // Label
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingMedium,
                      vertical: AppDimensions.paddingSmall,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.overlayLight,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusCircular),
                    ),
                    child: Text(
                      label,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Icon flip ở góc dưới phải
          Positioned(
            bottom: AppDimensions.spaceLarge,
            right: AppDimensions.spaceLarge,
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              decoration: BoxDecoration(
                color: AppColors.overlayLight,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: const Icon(
                Icons.flip,
                color: AppColors.textPrimary,
                size: AppDimensions.iconDefault,
              ),
            ),
          ),
          // Nút phát âm ở góc dưới trái
          Positioned(
            bottom: AppDimensions.spaceLarge,
            left: AppDimensions.spaceLarge,
            child: GestureDetector(
              onTap: () => _speak(text),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                decoration: BoxDecoration(
                  color: _isSpeaking
                      ? AppColors.primary.withValues(alpha: 0.5)
                      : AppColors.overlayLight,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMedium),
                ),
                child: Icon(
                  _isSpeaking ? Icons.stop : Icons.volume_up,
                  color: AppColors.textPrimary,
                  size: AppDimensions.iconDefault,
                ),
              ),
            ),
          ),
          // Swipe overlay khi vuốt
          if (_swipeDirection != null)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: _swipeDirection == SwipeDirection.right
                      ? AppColors.success.withValues(alpha: 0.3)
                      : AppColors.error.withValues(alpha: 0.3),
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusXLarge),
                ),
                child: Center(
                  child: Icon(
                    _swipeDirection == SwipeDirection.right
                        ? Icons.check_circle
                        : Icons.cancel,
                    color: AppColors.textPrimary,
                    size: AppDimensions.iconHuge,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Widget hiển thị hình ảnh trên thẻ
  Widget _buildCardImage() {
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: CachedNetworkImage(
          imageUrl: _currentCard!.imageURL!,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: AppColors.overlayLight,
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: AppColors.overlayLight,
            child: const Icon(
              Icons.image_not_supported,
              color: AppColors.textSecondary,
              size: AppDimensions.iconLarge,
            ),
          ),
        ),
      ),
    );
  }

  /// Widget các nút hành động
  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceLarge),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.close,
            label: 'Chưa nhớ',
            color: AppColors.error,
            onTap: _markAsNotRemembered,
          ),
          _buildActionButton(
            icon: _isSpeaking ? Icons.stop : Icons.volume_up,
            label: _isSpeaking ? 'Dừng' : 'Phát âm',
            color: AppColors.primary,
            onTap: _speakCurrentCard,
          ),
          _buildActionButton(
            icon: Icons.check,
            label: 'Đã nhớ',
            color: AppColors.success,
            onTap: _markAsRemembered,
          ),
        ],
      ),
    );
  }

  /// Widget nút hành động
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Container(
          margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceXSmall),
          padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.paddingSmall),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(
              color: color.withValues(alpha: 0.5),
              width: AppDimensions.borderThick,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: AppDimensions.iconDefault),
              const SizedBox(height: AppDimensions.spaceXSmall),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Enum hướng vuốt
enum SwipeDirection { left, right }
