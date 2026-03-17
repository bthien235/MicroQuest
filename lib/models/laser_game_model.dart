/// Model đại diện cho máy bay địch trong game Laser
class PlaneModel {
  final int id;
  double x;
  double y;
  final String front;
  final String back;
  final double speed;

  PlaneModel({
    required this.id,
    required this.x,
    required this.y,
    required this.front,
    required this.back,
    required this.speed,
  });
}

/// Model đại diện cho đạn laser
class BulletModel {
  double x;
  double y;
  final double targetX;
  final double targetY;
  final String front;
  final String back;
  final int targetPlaneId;
  bool reachedTarget = false;
  bool wrongHit = false;

  BulletModel({
    required this.x,
    required this.y,
    required this.targetX,
    required this.targetY,
    required this.front,
    required this.back,
    required this.targetPlaneId,
  });
}

/// Model đại diện cho ngôi sao nền
class StarModel {
  final double x;
  final double y;
  final double size;
  final double opacity;

  StarModel({
    required this.x,
    required this.y,
    required this.size,
    required this.opacity,
  });
}
