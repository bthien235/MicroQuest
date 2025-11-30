import 'package:cloud_firestore/cloud_firestore.dart';
import 'dtos/level_config_dto.dart';

class LevelApi {
  final FirebaseFirestore _firestore;

  LevelApi({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _levelsCollection =>
      _firestore.collection('levels');

  // Lấy tất cả levels
  Future<List<Map<String, dynamic>>> getAllLevels() async {
    final snapshot = await _levelsCollection.get();
    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        'data': doc.data() as Map<String, dynamic>,
      };
    }).toList();
  }

  // Lấy level theo ID
  Future<Map<String, dynamic>?> getLevelById(String id) async {
    final doc = await _levelsCollection.doc(id).get();
    if (!doc.exists) return null;
    return {
      'id': doc.id,
      'data': doc.data() as Map<String, dynamic>,
    };
  }

  // Tạo level mới
  Future<String> createLevel(LevelConfigDTO dto) async {
    final docRef = await _levelsCollection.add(dto.toMap());
    return docRef.id;
  }

  // Cập nhật level
  Future<void> updateLevel(String id, LevelConfigDTO dto) async {
    await _levelsCollection.doc(id).update(dto.toMap());
  }

  // Xóa level
  Future<void> deleteLevel(String id) async {
    await _levelsCollection.doc(id).delete();
  }

  /// Lấy tất cả levels dưới dạng DTO (để tính toán level)
  Future<List<LevelConfigDTO>> getAllLevelConfigs() async {
    final snapshot = await _levelsCollection
        .orderBy('level', descending: false)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return LevelConfigDTO.fromMap(data);
    }).toList();
  }
}
