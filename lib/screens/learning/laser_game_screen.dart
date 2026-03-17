import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/models/laser_game_model.dart';
import 'package:microquest/models/enums/learning_mode.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/helpers/laser_game_helper.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/mission_provider.dart';
import 'package:microquest/widgets/learning/laser_game/laser_game_background.dart';
import 'package:microquest/widgets/learning/laser_game/laser_game_danger_line.dart';
import 'package:microquest/widgets/learning/laser_game/laser_game_header.dart';
import 'package:microquest/widgets/learning/laser_game/laser_game_plane.dart';
import 'package:microquest/widgets/learning/laser_game/laser_game_bullet.dart';
import 'package:microquest/widgets/learning/laser_game/laser_game_gun.dart';
import 'package:microquest/widgets/learning/laser_game/laser_game_overlays.dart';

/// Màn hình game Laser - Bắn máy bay địch bằng từ vựng
class LaserGameScreen extends StatefulWidget {
  final LessonModel lesson;
  final List<CardModel> cards;

  const LaserGameScreen({super.key, required this.lesson, required this.cards});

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
  bool _showStartText = false;
  bool _showIntro = true; // Hiện màn giới thiệu khi mở

  // Game objects
  final List<PlaneModel> _planes = [];
  final List<BulletModel> _bullets = [];
  final List<CardModel> _ammoQueue = [];
  final List<StarModel> _stars = [];

  // Timers
  Timer? _gameTimer;
  Timer? _spawnTimer;
  Timer? _countdownTimer;

  // Game dimensions
  double _gameWidth = 0;
  double _gameHeight = 0;

  // Difficulty settings
  double _planeSpeed = LaserGameHelper.initialPlaneSpeed;
  int _spawnInterval = LaserGameHelper.initialSpawnInterval;

  // Helper & Animation
  final LaserGameHelper _helper = LaserGameHelper();
  late AnimationController _countdownAnimController;
  late Animation<double> _countdownScaleAnim;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _stars.addAll(_helper.generateStars());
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

  CardModel get _currentAmmo => _ammoQueue.first;

  void _startGame() {
    // Cancel tất cả timer cũ trước khi restart
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _countdownTimer?.cancel();

    setState(() {
      _score = 0;
      _lives = 3;
      _isGameOver = false;
      _isPaused = false;
      _isCountingDown = true;
      _countdown = 3;
      _showStartText = false;
      _showIntro = false;
      _planes.clear();
      _bullets.clear();
      _planeSpeed = LaserGameHelper.initialPlaneSpeed;
      _spawnInterval = LaserGameHelper.initialSpawnInterval;
      _ammoQueue
        ..clear()
        ..addAll(_helper.initAmmoQueue(widget.cards));
    });
    _startCountdown();
  }

  void _startCountdown() {
    _countdownAnimController.forward(from: 0);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _countdown--;
        if (_countdown > 0) {
          _countdownAnimController.forward(from: 0);
        }
      });
      if (_countdown <= 0) {
        timer.cancel();
        _countdownTimer = null;
        // Hiện chữ "BẮT ĐẦU" trong 1 giây
        setState(() => _showStartText = true);
        _countdownAnimController.forward(from: 0);
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            setState(() {
              _isCountingDown = false;
              _showStartText = false;
            });
            _startGameLoop();
          }
        });
      }
    });
  }

  void _startGameLoop() {
    _gameTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_isPaused && !_isGameOver && mounted) _updateGame();
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!_isGameOver && !_isPaused && mounted) {
        _spawnPlane();
        _startSpawning();
      }
    });
  }

  void _startSpawning() {
    _spawnTimer?.cancel();
    _spawnTimer = Timer.periodic(Duration(milliseconds: _spawnInterval), (_) {
      if (!_isPaused && !_isGameOver && mounted) _spawnPlane();
    });
  }

  void _spawnPlane() {
    if (!mounted) return;
    
    final plane = _helper.spawnPlane(
      gameWidth: _gameWidth,
      cards: widget.cards,
      ammoQueue: _ammoQueue,
      currentPlanes: _planes,
      planeSpeed: _planeSpeed,
    );
    if (plane != null && mounted) {
      setState(() => _planes.add(plane));
    }
  }

  void _updateGame() {
    if (!mounted) return;
    setState(() {
      // Cập nhật vị trí đạn
      for (var bullet in _bullets) {
        _helper.updateBullet(bullet);
      }
      // Cập nhật vị trí máy bay
      for (var plane in _planes) {
        _helper.updatePlane(plane);
      }
      _checkCollisions();
      _checkDangerZone();
      _updateDifficulty();
      // Spawn máy bay nếu không còn
      if (_planes.isEmpty && !_isGameOver) {
        _spawnPlane();
      }
    });
  }

  void _checkCollisions() {
    final bulletsToRemove = <BulletModel>[];
    final planesToRemove = <PlaneModel>[];

    for (var bullet in _bullets) {
      if (bullet.reachedTarget) {
        final targetPlane = _helper.findPlaneById(
          _planes,
          bullet.targetPlaneId,
        );

        if (targetPlane != null) {
          if (_helper.isBulletHitPlane(bullet, targetPlane)) {
            _score += 10;
            planesToRemove.add(targetPlane);
            bulletsToRemove.add(bullet);
            // Xóa đạn đầu tiên và thêm đạn mới
            if (_ammoQueue.isNotEmpty) {
              _ammoQueue.removeAt(0);
              _ammoQueue.add(_helper.getRandomAmmo(widget.cards));
            }
          } else {
            if (!bullet.wrongHit) {
              _score -= 5;
              bullet.wrongHit = true;
              if (_score < 0) {
                _gameOver();
                return;
              }
            }
            bulletsToRemove.add(bullet);
          }
        } else {
          bulletsToRemove.add(bullet);
        }
      }
    }

    _bullets.removeWhere((b) => bulletsToRemove.contains(b));
    _planes.removeWhere((p) => planesToRemove.contains(p));
  }

  void _checkDangerZone() {
    final dangerLineY = _helper.getDangerLineY(_gameHeight);
    final planesToRemove = <PlaneModel>[];

    for (var plane in _planes) {
      if (_helper.isPlaneInDangerZone(plane, dangerLineY)) {
        _lives--;
        planesToRemove.add(plane);
        if (_lives <= 0) _gameOver();
      }
    }
    _planes.removeWhere((p) => planesToRemove.contains(p));
  }

  void _updateDifficulty() {
    if (_score > 0 && _score % 50 == 0) {
      final difficulty = _helper.calculateDifficulty(_score);
      _planeSpeed = difficulty.speed;

      if (difficulty.interval != _spawnInterval) {
        _spawnInterval = difficulty.interval;
        _startSpawning();
      }
    }
  }

  void _shootAtPlane(PlaneModel plane) {
    if (_isGameOver || _isPaused || _isCountingDown || _ammoQueue.isEmpty)
      return;

    final gunX = _gameWidth / 2;
    final gunY = _gameHeight - LaserGameHelper.gunHeight;

    setState(() {
      _bullets.add(
        _helper.createBullet(
          gunX: gunX,
          gunY: gunY,
          targetPlane: plane,
          ammo: _currentAmmo,
        ),
      );
    });
  }

  void _gameOver() {
    _isGameOver = true;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();

    // Track learning completion khi game over
    _trackLearningCompletion();
  }

  Future<void> _trackLearningCompletion() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final classProvider = Provider.of<ClassProvider>(context, listen: false);
      final missionProvider = Provider.of<MissionProvider>(
        context,
        listen: false,
      );

      final uid = authProvider.user?.uid;
      if (uid == null) return;

      final userClassIds = classProvider.classes.map((c) => c.id).toList();

      final result = await missionProvider.recordLearningCompletion(
        uid: uid,
        mode: LearningMode.game,
        userClassIds: userClassIds,
        lessonId: widget.lesson.id,
      );

      if (result != null && result.hasCompletedMissions && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Hoàn thành ${result.completedMissions.length} nhiệm vụ! +${result.totalXpEarned} XP',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      // Ignore tracking errors
    }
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
      backgroundColor: const Color(0xFF0B0E17),
      body: LayoutBuilder(
        builder: (context, constraints) {
          _gameWidth = constraints.maxWidth;
          _gameHeight = constraints.maxHeight;
          return Stack(
            children: [
              LaserGameBackground(stars: _stars),
              LaserGameDangerLine(
                dangerLineY: _helper.getDangerLineY(_gameHeight),
              ),
              ..._planes.map(
                (p) => LaserGamePlane(plane: p, onTap: () => _shootAtPlane(p)),
              ),
              ..._bullets.map((b) => LaserGameBullet(bullet: b)),
              LaserGameGun(gameWidth: _gameWidth, ammoQueue: _ammoQueue),
              LaserGameHeader(
                lives: _lives,
                score: _score,
                isPaused: _isPaused,
                isGameOver: _isGameOver,
                hasPlanes: _planes.isNotEmpty,
                onBack: () => Navigator.of(context).pop(),
                onTogglePause: _togglePause,
              ),

              if (_showIntro) LaserGameStartOverlay(onStart: _startGame),
              if (_isPaused && !_isCountingDown)
                LaserGamePauseOverlay(
                  onResume: _togglePause,
                  onRestart: _startGame,
                ),
              if (_isGameOver && !_isCountingDown)
                LaserGameOverOverlay(
                  score: _score,
                  onRetry: _startGame,
                  onExit: () => Navigator.of(context).pop(),
                ),
              if (_isCountingDown)
                LaserGameCountdownOverlay(
                  countdown: _countdown,
                  showStartText: _showStartText,
                  scaleAnimation: _countdownScaleAnim,
                  animationController: _countdownAnimController,
                ),
            ],
          );
        },
      ),
    );
  }
}
