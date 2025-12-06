import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Màn hình game Laser - Tap vào máy bay để bắn
/// Đạn hiển thị front, máy bay hiển thị back - phải khớp cặp mới bắn hạ được
class LaserGameScreen extends StatefulWidget {
  final LessonModel lesson;
  final List<CardModel> cards;

  const LaserGameScreen({
    super.key,
    required this.lesson,
    required this.cards,
  });

  @override
  State<LaserGameScreen> createState() => _LaserGameScreenState();
}

class _LaserGameScreenState extends State<LaserGameScreen>
    with SingleTickerProviderStateMixin {
  // Game state
  int _score = 0;
  int _lives = 3;
  bool _isGameOver = false;
  bool _isPaused = false;
  bool _isCountingDown = false;
  int _countdown = 3;

  // Game objects
  final List<_Plane> _planes = [];
  final List<_Bullet> _bullets = [];

  // Ammo queue (5 viên đạn tiếp theo) - lưu CardModel để có cả front và back
  final List<CardModel> _ammoQueue = [];
  int _selectedAmmoIndex = 0;

  // Game loop
  Timer? _gameTimer;
  Timer? _spawnTimer;
  Timer? _countdownTimer;

  // Game area size
  double _gameWidth = 0;
  double _gameHeight = 0;

  // Difficulty settings
  double _planeSpeed = 0.5;
  int _spawnInterval = 3500;

  // Constants
  static const double _gunHeight = 80;
  static const double _ammoBarHeight = 80;
  static const double _dangerLineOffset = 100;
  static const double _planeWidth = 90;
  static const double _planeHeight = 55;
  static const double _bulletSize = 24;
  static const double _bulletSpeed = 10;

  final Random _random = Random();

  // Animation
  late AnimationController _countdownAnimController;
  late Animation<double> _countdownScaleAnim;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _countdownAnimController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _countdownScaleAnim = Tween<double>(begin: 2.0, end: 0.5).animate(
      CurvedAnimation(parent: _countdownAnimController, curve: Curves.easeOut),
    );
  }

  void _initAmmoQueue() {
    _ammoQueue.clear();
    _selectedAmmoIndex = 0;
    // Tạo 5 viên đạn ngẫu nhiên
    for (int i = 0; i < 5; i++) {
      _ammoQueue.add(widget.cards[_random.nextInt(widget.cards.length)]);
    }
  }

  void _addNewAmmoToQueue() {
    // Thêm 1 viên đạn mới vào cuối queue
    _ammoQueue.add(widget.cards[_random.nextInt(widget.cards.length)]);
  }

  CardModel get _currentAmmo => _ammoQueue[_selectedAmmoIndex];

  void _startGame() {
    setState(() {
      _score = 0;
      _lives = 3;
      _isGameOver = false;
      _isPaused = false;
      _isCountingDown = true;
      _countdown = 3;
      _planes.clear();
      _bullets.clear();
      _planeSpeed = 0.5;
      _spawnInterval = 3500;
      _initAmmoQueue();
    });
    _startCountdown();
  }

  void _startCountdown() {
    _countdownAnimController.forward(from: 0);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _countdown--;
        if (_countdown > 0) _countdownAnimController.forward(from: 0);
      });
      if (_countdown <= 0) {
        timer.cancel();
        _countdownTimer = null;
        setState(() => _isCountingDown = false);
        _startGameLoop();
      }
    });
  }

  void _startGameLoop() {
    _gameTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_isPaused && !_isGameOver) _updateGame();
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!_isGameOver && !_isPaused) {
        _spawnPlane();
        _startSpawning();
      }
    });
  }

  void _startSpawning() {
    _spawnTimer?.cancel();
    _spawnTimer = Timer.periodic(Duration(milliseconds: _spawnInterval), (_) {
      if (!_isPaused && !_isGameOver) _spawnPlane();
    });
  }

  void _spawnPlane() {
    if (_gameWidth <= 0 || _ammoQueue.isEmpty) return;

    // Đảm bảo ít nhất 1 máy bay khớp với đạn hiện tại
    final currentCard = _currentAmmo;
    final shouldSpawnMatching = _random.nextDouble() < 0.6; // 60% chance spawn matching

    CardModel cardToUse;
    if (shouldSpawnMatching || !_planes.any((p) => p.back == currentCard.back)) {
      // Spawn máy bay khớp với đạn hiện tại
      cardToUse = currentCard;
    } else {
      // Spawn máy bay ngẫu nhiên
      cardToUse = widget.cards[_random.nextInt(widget.cards.length)];
    }

    final x = _random.nextDouble() * (_gameWidth - _planeWidth);
    setState(() {
      _planes.add(_Plane(
        id: DateTime.now().millisecondsSinceEpoch,
        x: x,
        y: -_planeHeight,
        front: cardToUse.front,
        back: cardToUse.back,
        speed: _planeSpeed,
      ));
    });
  }

  void _updateGame() {
    setState(() {
      // Update bullets
      for (var bullet in _bullets) {
        final dx = bullet.targetX - bullet.x;
        final dy = bullet.targetY - bullet.y;
        final distance = sqrt(dx * dx + dy * dy);
        if (distance > _bulletSpeed) {
          bullet.x += (dx / distance) * _bulletSpeed;
          bullet.y += (dy / distance) * _bulletSpeed;
        } else {
          bullet.x = bullet.targetX;
          bullet.y = bullet.targetY;
          bullet.reachedTarget = true;
        }
      }

      // Update planes
      for (var plane in _planes) {
        plane.y += plane.speed;
      }

      _checkCollisions();
      _checkDangerZone();
      _updateDifficulty();
      
      // Spawn ngay khi hết máy bay
      if (_planes.isEmpty && !_isGameOver) {
        _spawnPlane();
      }
    });
  }

  void _checkCollisions() {
    final bulletsToRemove = <_Bullet>[];
    final planesToRemove = <_Plane>[];
    final ammoIndicesToRemove = <int>[]; // Lưu index đạn cần xóa khỏi queue

    for (var bullet in _bullets) {
      if (bullet.reachedTarget) {
        // Tìm máy bay theo ID
        _Plane? targetPlane;
        for (var plane in _planes) {
          if (plane.id == bullet.targetPlaneId) {
            targetPlane = plane;
            break;
          }
        }

        if (targetPlane != null) {
          // Kiểm tra front của đạn khớp với back của máy bay
          if (bullet.front == targetPlane.front && bullet.back == targetPlane.back) {
            // Bắn đúng! +10 điểm, đạn bay biến mất, máy bay biến mất
            _score += 10;
            planesToRemove.add(targetPlane);
            bulletsToRemove.add(bullet);
            // Đánh dấu xóa đạn khỏi queue và thêm đạn mới
            ammoIndicesToRemove.add(bullet.ammoIndex);
          } else {
            // Bắn sai! -5 điểm, đạn bay biến mất, đạn trong list KHÔNG xóa
            if (!bullet.wrongHit) {
              _score -= 5;
              bullet.wrongHit = true;
              // Kiểm tra thua nếu điểm âm
              if (_score < 0) {
                _gameOver();
                return;
              }
            }
            // Đạn bay vẫn biến mất trên màn hình
            bulletsToRemove.add(bullet);
          }
        } else {
          // Máy bay đã bị xóa (rơi xuống), xóa đạn bay
          bulletsToRemove.add(bullet);
        }
      }
    }

    _bullets.removeWhere((b) => bulletsToRemove.contains(b));
    _planes.removeWhere((p) => planesToRemove.contains(p));
    
    // Xóa đạn khỏi queue (chỉ khi bắn đúng) và thêm đạn mới
    // Sắp xếp giảm dần để xóa từ cuối lên đầu (tránh lỗi index)
    ammoIndicesToRemove.sort((a, b) => b.compareTo(a));
    for (var index in ammoIndicesToRemove) {
      if (index < _ammoQueue.length) {
        _ammoQueue.removeAt(index);
        _addNewAmmoToQueue();
        // Điều chỉnh selectedIndex nếu cần
        if (_selectedAmmoIndex >= _ammoQueue.length && _ammoQueue.isNotEmpty) {
          _selectedAmmoIndex = 0;
        }
      }
    }
  }

  void _checkDangerZone() {
    final dangerLine = _gameHeight - _gunHeight - _ammoBarHeight - _dangerLineOffset;
    final planesToRemove = <_Plane>[];
    for (var plane in _planes) {
      if (plane.y + _planeHeight >= dangerLine) {
        _lives--;
        planesToRemove.add(plane);
        if (_lives <= 0) _gameOver();
      }
    }
    _planes.removeWhere((p) => planesToRemove.contains(p));
  }

  void _updateDifficulty() {
    if (_score > 0 && _score % 50 == 0) {
      _planeSpeed = min(2.0, 0.5 + (_score / 250));
      final newInterval = max(1800, 3500 - (_score * 4));
      if (newInterval != _spawnInterval) {
        _spawnInterval = newInterval;
        _startSpawning();
      }
    }
  }

  void _shootAtPlane(_Plane plane) {
    if (_isGameOver || _isPaused || _isCountingDown || _ammoQueue.isEmpty) return;

    final gunX = _gameWidth / 2;
    final gunY = _gameHeight - _gunHeight - _ammoBarHeight;
    final targetX = plane.x + _planeWidth / 2;
    final targetY = plane.y + _planeHeight / 2;

    final ammo = _currentAmmo;

    setState(() {
      _bullets.add(_Bullet(
        x: gunX,
        y: gunY,
        targetX: targetX,
        targetY: targetY,
        front: ammo.front,
        back: ammo.back,
        targetPlaneId: plane.id,
        ammoIndex: _selectedAmmoIndex, // Lưu index để xóa sau khi bắn đúng
      ));
      // KHÔNG xóa đạn khỏi queue ở đây, chỉ xóa khi bắn đúng
    });
  }

  void _selectAmmo(int index) {
    if (index >= 0 && index < _ammoQueue.length) {
      setState(() => _selectedAmmoIndex = index);
    }
  }

  void _gameOver() {
    _isGameOver = true;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
  }

  void _togglePause() => setState(() => _isPaused = !_isPaused);

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _countdownTimer?.cancel();
    _countdownAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: _buildAppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          _gameWidth = constraints.maxWidth;
          _gameHeight = constraints.maxHeight;
          return Stack(
            children: [
              _buildGameArea(),
              _buildDangerLine(),
              ..._planes.map((p) => _buildPlane(p)),
              ..._bullets.map((b) => _buildBullet(b)),
              _buildGun(),
              _buildAmmoBar(),
              if (_score == 0 && _planes.isEmpty && !_isGameOver && !_isCountingDown)
                _buildStartOverlay(),
              if (_isCountingDown) _buildCountdownOverlay(),
              if (_isPaused) _buildPauseOverlay(),
              if (_isGameOver) _buildGameOverOverlay(),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primaryBackground,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: List.generate(3, (i) => Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Icon(
            i < _lives ? Icons.favorite : Icons.favorite_border,
            color: AppColors.error,
            size: 24,
          ),
        )),
      ),
      actions: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingMedium,
            vertical: AppDimensions.paddingSmall,
          ),
          margin: const EdgeInsets.only(right: AppDimensions.paddingSmall),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          child: Row(
            children: [
              const Icon(Icons.star, color: AppColors.warning, size: 20),
              const SizedBox(width: 4),
              Text('$_score', style: AppTextStyles.heading3.copyWith(color: AppColors.warning)),
            ],
          ),
        ),
        if (!_isGameOver && _planes.isNotEmpty)
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause, color: AppColors.textPrimary),
            onPressed: _togglePause,
          ),
      ],
    );
  }

  Widget _buildGameArea() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primaryBackground, AppColors.secondaryBackground],
        ),
      ),
    );
  }

  Widget _buildDangerLine() {
    final dangerY = _gameHeight - _gunHeight - _ammoBarHeight - _dangerLineOffset;
    return Positioned(
      left: 0, right: 0, top: dangerY,
      child: Container(
        height: 3,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            Colors.transparent,
            AppColors.error.withValues(alpha: 0.8),
            AppColors.error,
            AppColors.error.withValues(alpha: 0.8),
            Colors.transparent,
          ]),
          boxShadow: [BoxShadow(color: AppColors.error.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 2)],
        ),
      ),
    );
  }

  Widget _buildPlane(_Plane plane) {
    final isMatch = _ammoQueue.isNotEmpty && plane.back == _currentAmmo.back;
    return Positioned(
      left: plane.x, top: plane.y,
      child: GestureDetector(
        onTap: () => _shootAtPlane(plane),
        child: Container(
          width: _planeWidth,
          height: _planeHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isMatch
                  ? [AppColors.success.withValues(alpha: 0.9), AppColors.success.withValues(alpha: 0.7)]
                  : [AppColors.error.withValues(alpha: 0.9), AppColors.error.withValues(alpha: 0.7)],
            ),
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            border: Border.all(color: isMatch ? AppColors.success : AppColors.error, width: 2),
            boxShadow: [BoxShadow(
              color: (isMatch ? AppColors.success : AppColors.error).withValues(alpha: 0.4),
              blurRadius: 8, spreadRadius: 1,
            )],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.airplanemode_active, color: AppColors.textPrimary, size: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  plane.back.length > 10 ? '${plane.back.substring(0, 10)}...' : plane.back,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 10,
                  ),
                  textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBullet(_Bullet bullet) {
    return Positioned(
      left: bullet.x - _bulletSize / 2,
      top: bullet.y - _bulletSize / 2,
      child: Container(
        width: _bulletSize,
        height: _bulletSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [AppColors.warning, AppColors.warning.withValues(alpha: 0.7)]),
          boxShadow: [BoxShadow(color: AppColors.warning.withValues(alpha: 0.6), blurRadius: 10, spreadRadius: 2)],
        ),
      ),
    );
  }

  Widget _buildGun() {
    final currentAmmoText = _ammoQueue.isNotEmpty 
        ? (_currentAmmo.front.length > 6 ? '${_currentAmmo.front.substring(0, 6)}...' : _currentAmmo.front)
        : '';
    
    return Positioned(
      left: _gameWidth / 2 - 40,
      bottom: _ammoBarHeight + 10,
      child: Column(
        children: [
          // Hiển thị đạn hiện tại trên súng (chỉ front, không hiện nghĩa)
          if (_ammoQueue.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.warning, AppColors.warning.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: AppColors.warning.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 1)],
              ),
              child: Text(
                currentAmmoText,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primaryBackground,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          // Súng
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20), topRight: Radius.circular(20),
                bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8),
              ),
              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.5), blurRadius: 15, spreadRadius: 2)],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.keyboard_arrow_up, color: AppColors.textPrimary, size: 24),
                Icon(Icons.gps_fixed, color: AppColors.textPrimary, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmmoBar() {
    return Positioned(
      left: 0, right: 0, bottom: 0,
      child: Container(
        height: _ammoBarHeight,
        padding: const EdgeInsets.all(AppDimensions.paddingSmall),
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          border: Border(top: BorderSide(color: AppColors.borderLight, width: 1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Đạn (tap để chọn - tự nhớ nghĩa):', style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _ammoQueue.length,
                itemBuilder: (context, index) {
                  final ammo = _ammoQueue[index];
                  final isSelected = index == _selectedAmmoIndex;
                  return GestureDetector(
                    onTap: () => _selectAmmo(index),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(colors: [AppColors.warning, AppColors.warning.withValues(alpha: 0.8)])
                            : null,
                        color: isSelected ? null : AppColors.secondaryBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.warning : AppColors.borderLight,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected ? [BoxShadow(
                          color: AppColors.warning.withValues(alpha: 0.4), blurRadius: 8, spreadRadius: 1,
                        )] : null,
                      ),
                      child: Center(
                        child: Text(
                          ammo.front.length > 10 ? '${ammo.front.substring(0, 10)}...' : ammo.front,
                          style: AppTextStyles.caption.copyWith(
                            color: isSelected ? AppColors.primaryBackground : AppColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartOverlay() {
    return Container(
      color: AppColors.overlayDark.withValues(alpha: 0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.rocket_launch, color: AppColors.primary, size: 80),
            const SizedBox(height: AppDimensions.spaceLarge),
            Text('Laser Game', style: AppTextStyles.heading1.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: AppDimensions.spaceSmall),
            const Text('Đạn hiển thị FRONT - Máy bay hiển thị BACK', style: AppTextStyles.body2),
            const SizedBox(height: 4),
            const Text('Tap máy bay có nghĩa khớp với đạn!', style: AppTextStyles.body2),
            const SizedBox(height: AppDimensions.spaceXLarge),
            ElevatedButton(
              onPressed: _startGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusLarge)),
              ),
              child: Text('BẮT ĐẦU', style: AppTextStyles.button.copyWith(color: AppColors.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountdownOverlay() {
    return Container(
      color: AppColors.overlayDark.withValues(alpha: 0.7),
      child: Center(
        child: AnimatedBuilder(
          animation: _countdownAnimController,
          builder: (context, child) {
            return Transform.scale(
              scale: _countdownScaleAnim.value,
              child: Opacity(
                opacity: 1 - _countdownAnimController.value,
                child: Container(
                  width: 150, height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.5)]),
                    boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.5), blurRadius: 30, spreadRadius: 10)],
                  ),
                  child: Center(
                    child: Text('$_countdown', style: const TextStyle(color: AppColors.textPrimary, fontSize: 72, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: AppColors.overlayDark.withValues(alpha: 0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.pause_circle_filled, color: AppColors.primary, size: 80),
            const SizedBox(height: AppDimensions.spaceLarge),
            Text('TẠM DỪNG', style: AppTextStyles.heading1.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: AppDimensions.spaceXLarge),
            ElevatedButton(
              onPressed: _togglePause,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusLarge)),
              ),
              child: Text('TIẾP TỤC', style: AppTextStyles.button.copyWith(color: AppColors.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: AppColors.overlayDark.withValues(alpha: 0.9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sentiment_dissatisfied, color: AppColors.error, size: 80),
            const SizedBox(height: AppDimensions.spaceLarge),
            Text('GAME OVER', style: AppTextStyles.heading1.copyWith(color: AppColors.error)),
            const SizedBox(height: AppDimensions.spaceDefault),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: AppColors.warning, size: 32),
                  const SizedBox(width: 8),
                  Text('$_score điểm', style: AppTextStyles.heading2.copyWith(color: AppColors.warning)),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXLarge),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _startGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusLarge)),
                  ),
                  child: Text('CHƠI LẠI', style: AppTextStyles.button.copyWith(color: AppColors.textPrimary)),
                ),
                const SizedBox(width: AppDimensions.spaceDefault),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.textSecondary),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusLarge)),
                  ),
                  child: Text('THOÁT', style: AppTextStyles.button.copyWith(color: AppColors.textSecondary)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


/// Model máy bay - hiển thị back
class _Plane {
  final int id;
  double x;
  double y;
  final String front;
  final String back;
  final double speed;

  _Plane({
    required this.id,
    required this.x,
    required this.y,
    required this.front,
    required this.back,
    required this.speed,
  });
}

/// Model đạn - mang front và back để match
class _Bullet {
  double x;
  double y;
  final double targetX;
  final double targetY;
  final String front;
  final String back;
  final int targetPlaneId;
  final int ammoIndex; // Index trong ammoQueue để xóa khi bắn đúng
  bool reachedTarget = false;
  bool wrongHit = false; // Đánh dấu đã bắn sai (để không trừ điểm nhiều lần)

  _Bullet({
    required this.x,
    required this.y,
    required this.targetX,
    required this.targetY,
    required this.front,
    required this.back,
    required this.targetPlaneId,
    required this.ammoIndex,
  });
}
