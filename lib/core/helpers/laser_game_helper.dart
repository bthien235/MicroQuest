import 'dart:math';
import '../../models/card_model.dart';
import '../../models/laser_game_model.dart';

/// Helper class chứa các hằng số và logic tính toán cho Laser Game
class LaserGameHelper {
  // Game settings
  static const double gunHeight = 140;
  static const double dangerLineOffset = 100;
  static const double planeWidth = 100;
  static const double planeHeight = 60;
  static const double bulletSpeed = 18;
  static const double initialPlaneSpeed = 0.8;
  static const int initialSpawnInterval = 2000;
  static const int minSpawnInterval = 1000;
  static const double maxPlaneSpeed = 2.0;
  static const int starCount = 50;
  static const int ammoQueueSize = 6;

  final Random _random = Random();

  /// Tạo danh sách ngôi sao nền
  List<StarModel> generateStars() {
    return List.generate(starCount, (_) => StarModel(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      size: _random.nextDouble() * 2 + 1,
      opacity: _random.nextDouble() * 0.5 + 0.3,
    ));
  }

  /// Khởi tạo hàng đạn
  List<CardModel> initAmmoQueue(List<CardModel> cards) {
    return List.generate(
      ammoQueueSize,
      (_) => cards[_random.nextInt(cards.length)],
    );
  }

  /// Thêm đạn mới vào hàng đợi
  CardModel getRandomAmmo(List<CardModel> cards) {
    return cards[_random.nextInt(cards.length)];
  }

  /// Tính vị trí danger line
  double getDangerLineY(double gameHeight) {
    return gameHeight - gunHeight - dangerLineOffset;
  }

  /// Spawn máy bay mới với logic cân bằng
  PlaneModel? spawnPlane({
    required double gameWidth,
    required List<CardModel> cards,
    required List<CardModel> ammoQueue,
    required List<PlaneModel> currentPlanes,
    required double planeSpeed,
  }) {
    if (gameWidth <= 0 || ammoQueue.isEmpty) return null;

    final cardToUse = _selectCardForPlane(
      cards: cards,
      ammoQueue: ammoQueue,
      currentPlanes: currentPlanes,
    );

    final x = _random.nextDouble() * (gameWidth - planeWidth);
    
    return PlaneModel(
      id: DateTime.now().millisecondsSinceEpoch,
      x: x,
      y: -planeHeight,
      front: cardToUse.front,
      back: cardToUse.back,
      speed: planeSpeed,
    );
  }

  /// Chọn card để spawn máy bay với logic cân bằng
  CardModel _selectCardForPlane({
    required List<CardModel> cards,
    required List<CardModel> ammoQueue,
    required List<PlaneModel> currentPlanes,
  }) {
    // Tính tỷ lệ máy bay hiện tại khớp với ammo queue
    final matchingPlanesCount = currentPlanes.where((plane) {
      return ammoQueue.any((ammo) => 
        ammo.front == plane.front && ammo.back == plane.back
      );
    }).length;

    final totalPlanes = currentPlanes.length;
    final currentMatchRate = totalPlanes > 0 
        ? matchingPlanesCount / totalPlanes 
        : 0.0;

    // Nếu tỷ lệ khớp < 70%, ưu tiên spawn máy bay khớp với ammo queue
    final shouldSpawnMatching = currentMatchRate < 0.7 || _random.nextDouble() < 0.75;

    CardModel cardToUse;

    if (shouldSpawnMatching) {
      final weightedIndex = _getWeightedAmmoIndex(ammoQueue.length);
      cardToUse = ammoQueue[weightedIndex];
    } else {
      // Spawn máy bay không khớp
      final nonMatchingCards = cards.where((card) {
        return !ammoQueue.any((ammo) => 
          ammo.front == card.front && ammo.back == card.back
        );
      }).toList();

      if (nonMatchingCards.isNotEmpty) {
        cardToUse = nonMatchingCards[_random.nextInt(nonMatchingCards.length)];
      } else {
        cardToUse = cards[_random.nextInt(cards.length)];
      }
    }

    // Đảm bảo không spawn quá nhiều máy bay giống nhau
    final sameCardPlanesCount = currentPlanes.where((p) =>
      p.front == cardToUse.front && p.back == cardToUse.back
    ).length;

    if (sameCardPlanesCount >= 2 && shouldSpawnMatching && ammoQueue.length > 1) {
      final otherCards = ammoQueue.where((ammo) =>
        ammo.front != cardToUse.front || ammo.back != cardToUse.back
      ).toList();
      if (otherCards.isNotEmpty) {
        cardToUse = otherCards[_random.nextInt(otherCards.length)];
      }
    }

    return cardToUse;
  }

  /// Trả về index trong ammo queue với trọng số ưu tiên đầu queue
  int _getWeightedAmmoIndex(int queueLength) {
    if (queueLength == 1) return 0;

    final weights = List.generate(queueLength, (i) => queueLength - i);
    final totalWeight = weights.reduce((a, b) => a + b);

    var randomValue = _random.nextInt(totalWeight);
    for (int i = 0; i < weights.length; i++) {
      randomValue -= weights[i];
      if (randomValue < 0) return i;
    }
    return 0;
  }

  /// Cập nhật vị trí đạn
  void updateBullet(BulletModel bullet) {
    final dx = bullet.targetX - bullet.x;
    final dy = bullet.targetY - bullet.y;
    final distance = sqrt(dx * dx + dy * dy);
    
    if (distance > bulletSpeed) {
      bullet.x += (dx / distance) * bulletSpeed;
      bullet.y += (dy / distance) * bulletSpeed;
    } else {
      bullet.x = bullet.targetX;
      bullet.y = bullet.targetY;
      bullet.reachedTarget = true;
    }
  }

  /// Cập nhật vị trí máy bay
  void updatePlane(PlaneModel plane) {
    plane.y += plane.speed;
  }

  /// Kiểm tra đạn có trúng máy bay không
  bool isBulletHitPlane(BulletModel bullet, PlaneModel plane) {
    return bullet.front == plane.front && bullet.back == plane.back;
  }

  /// Tính độ khó mới dựa trên điểm
  ({double speed, int interval}) calculateDifficulty(int score) {
    final newSpeed = min(maxPlaneSpeed, initialPlaneSpeed + (score / 200));
    final newInterval = max(minSpawnInterval, initialSpawnInterval - (score * 3));
    return (speed: newSpeed, interval: newInterval);
  }

  /// Tạo đạn mới
  BulletModel createBullet({
    required double gunX,
    required double gunY,
    required PlaneModel targetPlane,
    required CardModel ammo,
  }) {
    return BulletModel(
      x: gunX,
      y: gunY,
      targetX: targetPlane.x + planeWidth / 2,
      targetY: targetPlane.y + planeHeight / 2,
      front: ammo.front,
      back: ammo.back,
      targetPlaneId: targetPlane.id,
    );
  }

  /// Tìm máy bay theo ID
  PlaneModel? findPlaneById(List<PlaneModel> planes, int id) {
    for (var plane in planes) {
      if (plane.id == id) return plane;
    }
    return null;
  }

  /// Kiểm tra máy bay có vào vùng nguy hiểm không
  bool isPlaneInDangerZone(PlaneModel plane, double dangerLineY) {
    return plane.y + planeHeight >= dangerLineY;
  }

  /// Truncate text với độ dài tối đa
  String truncateText(String text, int maxLength) {
    if (text.length > maxLength) {
      return '${text.substring(0, maxLength)}..';
    }
    return text;
  }
}
