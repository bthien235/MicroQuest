import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

/// API layer để sinh mã code unique trên toàn hệ thống
/// Đảm bảo không có mã trùng giữa lessons, classes, testRooms, matchRooms
class CodeGeneratorApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Random _random = Random();

  /// Sinh mã 6 số unique trên toàn hệ thống
  /// Kiểm tra tất cả collections để đảm bảo không trùng
  Future<String> generateUniqueCode() async {
    const maxAttempts = 20;

    for (int i = 0; i < maxAttempts; i++) {
      // Sinh mã ngẫu nhiên 6 số (100000 - 999999)
      final code = (100000 + _random.nextInt(900000)).toString();

      // Kiểm tra trùng trong tất cả collections
      final isUnique = await _isCodeUnique(code);

      if (isUnique) {
        return code;
      }

      // Delay nhỏ để tránh rate limit
      await Future.delayed(const Duration(milliseconds: 5));
    }

    throw Exception('Không thể tạo mã unique sau $maxAttempts lần thử');
  }

  /// Kiểm tra mã có unique trên toàn hệ thống không
  Future<bool> _isCodeUnique(String code) async {
    // Chạy song song tất cả các query để tối ưu performance
    final results = await Future.wait([
      _checkLessonShareCode(code),
      _checkClassShareCode(code),
      _checkTestRoomCode(code),
      _checkMatchRoomCode(code),
    ]);

    // Nếu tất cả đều không tìm thấy => unique
    return results.every((found) => !found);
  }

  /// Kiểm tra mã trong lessons collection
  Future<bool> _checkLessonShareCode(String code) async {
    final snapshot = await _firestore
        .collection('lessons')
        .where('shareCode', isEqualTo: code)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  /// Kiểm tra mã trong classes collection
  Future<bool> _checkClassShareCode(String code) async {
    final snapshot = await _firestore
        .collection('classes')
        .where('shareCode', isEqualTo: code)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  /// Kiểm tra mã trong testRooms collection (chỉ phòng đang waiting)
  Future<bool> _checkTestRoomCode(String code) async {
    final snapshot = await _firestore
        .collection('testRooms')
        .where('roomCode', isEqualTo: code)
        .where('status', isEqualTo: 'waiting')
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  /// Kiểm tra mã trong matchRooms collection (chỉ phòng đang waiting)
  Future<bool> _checkMatchRoomCode(String code) async {
    final snapshot = await _firestore
        .collection('matchRooms')
        .where('roomCode', isEqualTo: code)
        .where('status', isEqualTo: 'waiting')
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }
}
