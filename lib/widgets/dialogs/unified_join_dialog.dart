import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/test_room_provider.dart';
import '../../providers/match_room_provider.dart';
import '../../screens/learning/test_room_screen.dart';
import '../../screens/learning/match_room_screen.dart';

/// Enum cho loại kết quả tham gia
enum UnifiedJoinResultType { success, warning, error }

/// Kết quả từ dialog thống nhất
class UnifiedJoinResult {
  final UnifiedJoinResultType type;
  final String message;
  final bool shouldRefresh;

  UnifiedJoinResult({
    required this.type,
    required this.message,
    this.shouldRefresh = false,
  });
}

/// Dialog thống nhất để tham gia bằng mã hoặc quét QR
/// Tự động nhận diện loại: phòng kiểm tra, phòng ghép thẻ, lớp học, bộ thẻ
class UnifiedJoinDialog extends StatefulWidget {
  /// Tab mặc định khi mở dialog: 0 = nhập mã, 1 = quét QR
  final int initialTabIndex;

  const UnifiedJoinDialog({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<UnifiedJoinDialog> createState() => _UnifiedJoinDialogState();
}

class _UnifiedJoinDialogState extends State<UnifiedJoinDialog>
    with SingleTickerProviderStateMixin {
  final TextEditingController _codeController = TextEditingController();
  late TabController _tabController;
  MobileScannerController? _scannerController;
  bool _isLoading = false;
  bool _isScanning = true;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    _tabController.addListener(_onTabChanged);
    
    // Nếu mở tab QR mặc định, khởi tạo scanner ngay
    if (widget.initialTabIndex == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initScanner();
        setState(() {});
      });
    }
  }

  void _onTabChanged() {
    if (_tabController.index == 1) {
      // Tab QR Scanner
      _initScanner();
    } else {
      // Tab nhập mã
      _disposeScanner();
    }
    setState(() {});
  }

  void _initScanner() {
    _scannerController ??= MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
    _isScanning = true;
  }

  void _disposeScanner() {
    _scannerController?.dispose();
    _scannerController = null;
    _isScanning = false;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _tabController.dispose();
    _disposeScanner();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.9).clamp(280.0, 420.0);
    final dialogMaxHeight = (screenSize.height * 0.75).clamp(350.0, 550.0);

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: dialogMaxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            _buildTabBar(),
            Flexible(
              child: _isLoading ? _buildLoadingView() : _buildTabContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Row(
        children: [
          const Icon(
            Icons.qr_code_scanner,
            color: AppColors.primary,
            size: AppDimensions.iconLarge,
          ),
          const SizedBox(width: AppDimensions.spaceSmall),
          const Expanded(
            child: Text(
              'Tham gia',
              style: AppTextStyles.heading2,
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textSecondary,
        dividerColor: AppColors.transparent,
        tabs: const [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.keyboard, size: AppDimensions.iconSmall),
                SizedBox(width: AppDimensions.spaceSmall),
                Text('Nhập mã'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_scanner, size: AppDimensions.iconSmall),
                SizedBox(width: AppDimensions.spaceSmall),
                Text('Quét QR'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: AppDimensions.spaceDefault),
          Text(
            _statusMessage ?? 'Đang xử lý...',
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildCodeInputTab(),
        _buildQRScannerTab(),
      ],
    );
  }

  Widget _buildCodeInputTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Nhập mã 6 số để tham gia lớp học, bộ thẻ hoặc phòng chơi',
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: AppTextStyles.dialogTitle.copyWith(
              letterSpacing: AppDimensions.spaceSmall,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: '000000',
              hintStyle: AppTextStyles.dialogTitle.copyWith(
                color: AppColors.textHint.withValues(alpha: 0.5),
                letterSpacing: AppDimensions.spaceSmall,
              ),
              counterText: '',
              filled: true,
              fillColor: AppColors.secondaryBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: AppDimensions.borderThick,
                ),
              ),
            ),
            onSubmitted: (_) => _handleJoinByCode(),
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleJoinByCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.paddingMedium,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                ),
              ),
              child: Text(
                'Tham gia',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRScannerTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Quét mã QR để tham gia tự động',
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Responsive scanner height based on available width
                final scannerHeight = (constraints.maxWidth * 0.7).clamp(180.0, 250.0);
                final overlaySize = scannerHeight * 0.8;
                
                return SizedBox(
                  height: scannerHeight,
                  child: _tabController.index == 1 && _scannerController != null
                      ? Stack(
                          children: [
                            MobileScanner(
                              controller: _scannerController!,
                              onDetect: _onQRDetected,
                            ),
                            // Overlay với viền quét
                            Center(
                              child: Container(
                                width: overlaySize,
                                height: overlaySize,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: AppDimensions.borderExtraThick,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusMedium,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Container(
                          color: AppColors.secondaryBackground,
                          child: const Center(
                            child: Icon(
                              Icons.qr_code_scanner,
                              size: AppDimensions.iconHuge,
                              color: AppColors.textHint,
                            ),
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _onQRDetected(BarcodeCapture capture) {
    if (!_isScanning || _isLoading) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    final code = barcode!.rawValue!;
    _isScanning = false;

    // Xử lý mã QR
    _processCode(code);
  }

  Future<void> _handleJoinByCode() async {
    final code = _codeController.text.trim();

    if (code.isEmpty) {
      _showError('Vui lòng nhập mã');
      return;
    }

    if (code.length != 6) {
      _showError('Mã phải là 6 chữ số');
      return;
    }

    await _processCode(code);
  }

  Future<void> _processCode(String code) async {
    // Chuẩn hóa mã (chỉ lấy 6 số cuối nếu là URL hoặc chuỗi dài)
    final normalizedCode = _extractCode(code);
    if (normalizedCode == null) {
      _showError('Mã không hợp lệ');
      _isScanning = true;
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.uid;

    if (userId == null) {
      _showError('Vui lòng đăng nhập');
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Đang tìm kiếm...';
    });

    // Tự động tìm kiếm theo thứ tự ưu tiên
    // 1. Phòng kiểm tra (test room)
    // 2. Phòng ghép thẻ (match room)
    // 3. Lớp học (class)
    // 4. Bộ thẻ (lesson)

    // 1. Thử tìm phòng kiểm tra
    setState(() => _statusMessage = 'Đang tìm phòng kiểm tra...');
    final testRoomResult = await _tryJoinTestRoom(normalizedCode);
    if (testRoomResult != null) return;

    // 2. Thử tìm phòng ghép thẻ
    setState(() => _statusMessage = 'Đang tìm phòng ghép thẻ...');
    final matchRoomResult = await _tryJoinMatchRoom(normalizedCode);
    if (matchRoomResult != null) return;

    // 3. Thử tìm lớp học
    setState(() => _statusMessage = 'Đang tìm lớp học...');
    final classResult = await _tryJoinClass(normalizedCode, userId);
    if (classResult != null) {
      _returnResult(classResult);
      return;
    }

    // 4. Thử tìm bộ thẻ
    setState(() => _statusMessage = 'Đang tìm bộ thẻ...');
    final lessonResult = await _tryJoinLesson(normalizedCode, userId);
    if (lessonResult != null) {
      _returnResult(lessonResult);
      return;
    }

    // Không tìm thấy gì
    setState(() {
      _isLoading = false;
      _isScanning = true;
    });
    _showError('Không tìm thấy mã này');
  }

  String? _extractCode(String input) {
    // Nếu là 6 số thuần túy
    if (RegExp(r'^\d{6}$').hasMatch(input)) {
      return input;
    }

    // Tìm 6 số liên tiếp trong chuỗi (cho trường hợp URL hoặc QR phức tạp)
    final match = RegExp(r'\d{6}').firstMatch(input);
    return match?.group(0);
  }

  Future<bool?> _tryJoinTestRoom(String code) async {
    try {
      final testRoomProvider = Provider.of<TestRoomProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
      final user = authProvider.user;

      if (user == null) return null;

      await testRoomProvider.joinRoom(roomCode: code, user: user);

      final roomState = testRoomProvider.roomState;
      if (roomState.isError || roomState.data == null) {
        return null;
      }

      final room = roomState.data!;
      final cards = await lessonProvider.getCards(room.lessonId);

      if (cards.isEmpty) {
        testRoomProvider.leaveRoom();
        return null;
      }

      if (!mounted) return true;

      // Đóng dialog và navigate đến phòng
      Navigator.pop(context);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TestRoomScreen(cards: cards, isHost: false),
        ),
      );

      return true;
    } catch (e) {
      return null;
    }
  }

  Future<bool?> _tryJoinMatchRoom(String code) async {
    try {
      final matchRoomProvider = Provider.of<MatchRoomProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
      final user = authProvider.user;

      if (user == null) return null;

      await matchRoomProvider.joinRoom(roomCode: code, user: user);

      final roomState = matchRoomProvider.roomState;
      if (roomState.isError || roomState.data == null) {
        return null;
      }

      final room = roomState.data!;
      final cards = await lessonProvider.getCards(room.lessonId);

      if (cards.isEmpty) {
        matchRoomProvider.leaveRoom();
        return null;
      }

      if (!mounted) return true;

      // Đóng dialog và navigate đến phòng
      Navigator.pop(context);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MatchRoomScreen(cards: cards, isHost: false),
        ),
      );

      return true;
    } catch (e) {
      return null;
    }
  }

  Future<UnifiedJoinResult?> _tryJoinClass(String code, String userId) async {
    try {
      final classProvider = Provider.of<ClassProvider>(context, listen: false);
      final result = await classProvider.joinClassByCode(code, userId);

      if (result == null) return null;

      final errorMsg = classProvider.errorMessage ?? '';
      if (errorMsg == 'Bạn đã là thành viên của lớp này') {
        return UnifiedJoinResult(
          type: UnifiedJoinResultType.warning,
          message: errorMsg,
        );
      }

      return UnifiedJoinResult(
        type: UnifiedJoinResultType.success,
        message: 'Đã tham gia lớp "${result.name}"',
        shouldRefresh: true,
      );
    } catch (e) {
      return null;
    }
  }

  Future<UnifiedJoinResult?> _tryJoinLesson(String code, String userId) async {
    try {
      final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
      final result = await lessonProvider.saveLessonByCode(code, userId);

      if (result == null) return null;

      final errorMsg = lessonProvider.errorMessage ?? '';
      if (errorMsg == 'Bạn đã lưu bộ thẻ này rồi' ||
          errorMsg == 'Đây là bộ thẻ của bạn') {
        return UnifiedJoinResult(
          type: UnifiedJoinResultType.warning,
          message: errorMsg,
        );
      }

      return UnifiedJoinResult(
        type: UnifiedJoinResultType.success,
        message: 'Đã lưu bộ thẻ "${result.title}"',
        shouldRefresh: true,
      );
    } catch (e) {
      return null;
    }
  }

  void _returnResult(UnifiedJoinResult result) {
    if (mounted) {
      Navigator.pop(context, result);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }
}
