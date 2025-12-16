import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Service tạo dữ liệu mẫu cho MicroQuest
/// Có thể gọi từ Admin Dashboard hoặc chạy riêng
class SeedDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Random _random = Random();

  // Vietnamese names
  static const _firstNames = [
    'Minh', 'Hùng', 'Dũng', 'Tuấn', 'Hoàng', 'Nam', 'Đức', 'Thành', 'Phong', 'Long',
    'Linh', 'Hương', 'Lan', 'Mai', 'Ngọc', 'Thảo', 'Hà', 'Trang', 'Yến', 'Hạnh',
    'Anh', 'Bình', 'Cường', 'Duy', 'Giang', 'Hiếu', 'Khoa', 'Lâm', 'Quang', 'Sơn',
  ];

  static const _lastNames = [
    'Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng', 'Huỳnh', 'Phan', 'Vũ', 'Võ', 'Đặng',
    'Bùi', 'Đỗ', 'Hồ', 'Ngô', 'Dương', 'Lý', 'Đinh', 'Trương', 'Cao', 'Lương',
  ];

  // Lesson data
  static const _lessonTopics = [
    {'title': 'Từ vựng IELTS - Education', 'tags': ['ielts', 'education'], 'desc': 'Từ vựng chủ đề giáo dục cho IELTS'},
    {'title': 'Ngữ pháp tiếng Anh cơ bản', 'tags': ['grammar', 'basic'], 'desc': 'Các cấu trúc ngữ pháp cơ bản'},
    {'title': 'TOEIC Vocabulary - Business', 'tags': ['toeic', 'business'], 'desc': 'Từ vựng kinh doanh cho TOEIC'},
    {'title': 'English Idioms', 'tags': ['idioms', 'advanced'], 'desc': 'Thành ngữ tiếng Anh thông dụng'},
    {'title': 'Phrasal Verbs', 'tags': ['phrasal-verbs'], 'desc': 'Cụm động từ hay gặp'},
    {'title': 'IT Vocabulary', 'tags': ['it', 'technical'], 'desc': 'Từ vựng công nghệ thông tin'},
    {'title': 'Daily Conversation', 'tags': ['speaking', 'daily'], 'desc': 'Giao tiếp hàng ngày'},
    {'title': 'IELTS Writing Task 2', 'tags': ['ielts', 'writing'], 'desc': 'Từ vựng cho Writing Task 2'},
    {'title': 'Medical English', 'tags': ['medical', 'health'], 'desc': 'Tiếng Anh y khoa'},
    {'title': 'Travel English', 'tags': ['travel', 'tourism'], 'desc': 'Tiếng Anh du lịch'},
  ];

  static const _classNames = [
    'IELTS 7.0 - K2024',
    'English Communication A1',
    'TOEIC 600+ Intensive',
    'Academic Writing',
    'Business English Pro',
  ];

  // Flashcard data
  static const _flashcardSets = {
    'education': [
      {'front': 'curriculum', 'back': 'chương trình giảng dạy'},
      {'front': 'scholarship', 'back': 'học bổng'},
      {'front': 'tuition fee', 'back': 'học phí'},
      {'front': 'undergraduate', 'back': 'sinh viên đại học'},
      {'front': 'postgraduate', 'back': 'nghiên cứu sinh'},
      {'front': 'dissertation', 'back': 'luận văn'},
      {'front': 'semester', 'back': 'học kỳ'},
      {'front': 'enrollment', 'back': 'sự ghi danh'},
      {'front': 'faculty', 'back': 'khoa, giảng viên'},
      {'front': 'diploma', 'back': 'bằng cấp'},
    ],
    'business': [
      {'front': 'revenue', 'back': 'doanh thu'},
      {'front': 'profit margin', 'back': 'biên lợi nhuận'},
      {'front': 'stakeholder', 'back': 'bên liên quan'},
      {'front': 'merger', 'back': 'sáp nhập'},
      {'front': 'acquisition', 'back': 'mua lại'},
      {'front': 'quarterly report', 'back': 'báo cáo quý'},
      {'front': 'market share', 'back': 'thị phần'},
      {'front': 'ROI', 'back': 'tỷ suất hoàn vốn'},
    ],
    'grammar': [
      {'front': 'Present Simple', 'back': 'Thì hiện tại đơn - thói quen, sự thật'},
      {'front': 'Past Simple', 'back': 'Thì quá khứ đơn - đã xảy ra và kết thúc'},
      {'front': 'Present Perfect', 'back': 'Hiện tại hoàn thành - have/has + V3'},
      {'front': 'Future Simple', 'back': 'Tương lai đơn - will + V'},
      {'front': 'Conditional Type 1', 'back': 'Điều kiện loại 1 - If + present, will + V'},
      {'front': 'Passive Voice', 'back': 'Câu bị động - be + V3'},
    ],
    'idioms': [
      {'front': 'break the ice', 'back': 'phá vỡ sự ngại ngùng'},
      {'front': 'piece of cake', 'back': 'dễ như ăn bánh'},
      {'front': 'hit the nail on the head', 'back': 'nói trúng vấn đề'},
      {'front': 'cost an arm and a leg', 'back': 'rất đắt đỏ'},
      {'front': 'once in a blue moon', 'back': 'hiếm khi'},
      {'front': 'under the weather', 'back': 'không khỏe'},
    ],
    'general': [
      {'front': 'accomplish', 'back': 'hoàn thành'},
      {'front': 'acquire', 'back': 'có được'},
      {'front': 'adequate', 'back': 'đầy đủ'},
      {'front': 'analyze', 'back': 'phân tích'},
      {'front': 'approach', 'back': 'tiếp cận'},
      {'front': 'assess', 'back': 'đánh giá'},
      {'front': 'benefit', 'back': 'lợi ích'},
      {'front': 'concept', 'back': 'khái niệm'},
    ],
  };


  /// Seed tất cả dữ liệu mẫu
  /// Trả về thông báo kết quả
  Future<String> seedAll({
    int userCount = 20,
    bool seedLevels = true,
    bool seedUsers = true,
    bool seedLessons = true,
    bool seedClasses = true,
    bool seedMissions = true,
  }) async {
    final results = <String>[];

    try {
      List<String> userIds = [];
      List<String> lessonIds = [];

      // 1. Seed level configs
      if (seedLevels) {
        await _seedLevelConfigs();
        results.add('✓ Đã tạo 50 level configs');
      }

      // 2. Seed users
      if (seedUsers) {
        userIds = await _seedUsers(userCount);
        results.add('✓ Đã tạo $userCount users');
      } else {
        // Lấy user IDs hiện có
        final snapshot = await _firestore.collection('users').limit(20).get();
        userIds = snapshot.docs.map((d) => d.id).toList();
      }

      // 3. Seed lessons
      if (seedLessons && userIds.isNotEmpty) {
        lessonIds = await _seedLessons(userIds);
        results.add('✓ Đã tạo ${_lessonTopics.length} lessons với flashcards');
      } else {
        final snapshot = await _firestore.collection('lessons').limit(10).get();
        lessonIds = snapshot.docs.map((d) => d.id).toList();
      }

      // 4. Seed classes
      if (seedClasses && userIds.isNotEmpty && lessonIds.isNotEmpty) {
        await _seedClasses(userIds, lessonIds);
        results.add('✓ Đã tạo ${_classNames.length} classes');
      }

      // 5. Seed missions
      if (seedMissions) {
        await _seedMissions();
        results.add('✓ Đã tạo 5 missions');
      }

      return results.join('\n');
    } catch (e) {
      return 'Lỗi: $e';
    }
  }

  /// Seed level configs (1-50)
  Future<void> _seedLevelConfigs() async {
    final batch = _firestore.batch();
    final levelsRef = _firestore.collection('levelConfigs');

    for (int level = 1; level <= 50; level++) {
      final xpRequired = level * level * 100;
      batch.set(levelsRef.doc('level_$level'), {
        'level': level,
        'xpRequired': xpRequired,
      });
    }

    await batch.commit();
  }

  /// Seed users với tên Việt Nam
  Future<List<String>> _seedUsers(int count) async {
    final List<String> userIds = [];
    final now = DateTime.now();

    for (int i = 0; i < count; i++) {
      final firstName = _firstNames[_random.nextInt(_firstNames.length)];
      final lastName = _lastNames[_random.nextInt(_lastNames.length)];
      final displayName = '$lastName $firstName';
      final email = '${_normalize(firstName)}${_random.nextInt(1000)}@example.com';

      final level = _random.nextInt(20) + 1;
      final xp = level * level * 100 + _random.nextInt(level * 100);
      final streak = _random.nextInt(30);
      final longestStreak = streak + _random.nextInt(20);
      final daysAgo = _random.nextInt(7);

      final userId = 'seed_user_${i + 1}_${_generateId(6)}';
      userIds.add(userId);

      await _firestore.collection('users').doc(userId).set({
        'displayName': displayName,
        'email': email,
        'avatarUrl': null,
        'level': level,
        'xp': xp,
        'streak': streak,
        'longestStreak': longestStreak,
        'lastActiveDate': Timestamp.fromDate(now.subtract(Duration(days: daysAgo))),
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: 30 + _random.nextInt(60)))),
        'updatedAt': Timestamp.fromDate(now.subtract(Duration(days: daysAgo))),
        'achievements': _generateAchievements(),
        'savedLessons': <String>[],
        'role': i == 0 ? 'admin' : 'user',
      });
    }

    return userIds;
  }

  /// Seed lessons với flashcards
  Future<List<String>> _seedLessons(List<String> userIds) async {
    final List<String> lessonIds = [];
    final now = DateTime.now();

    for (int i = 0; i < _lessonTopics.length; i++) {
      final topic = _lessonTopics[i];
      final creatorId = userIds[_random.nextInt(userIds.length)];
      final lessonId = 'seed_lesson_${i + 1}_${_generateId(6)}';
      lessonIds.add(lessonId);

      // Chọn flashcard set phù hợp
      final flashcards = _getFlashcardsForTopic(topic['tags'] as List<String>);

      await _firestore.collection('lessons').doc(lessonId).set({
        'title': topic['title'],
        'description': topic['desc'],
        'creatorId': creatorId,
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: _random.nextInt(30)))),
        'updatedAt': Timestamp.fromDate(now.subtract(Duration(days: _random.nextInt(7)))),
        'totalCards': flashcards.length,
        'studyCount': _random.nextInt(100) + 10,
        'tags': topic['tags'],
        'shareCode': _generateShareCode(),
      });

      // Tạo flashcards subcollection
      for (int j = 0; j < flashcards.length; j++) {
        final card = flashcards[j];
        await _firestore
            .collection('lessons')
            .doc(lessonId)
            .collection('cards')
            .doc('card_${j + 1}')
            .set({
          'front': card['front'],
          'back': card['back'],
          'imageURL': null,
          'order': j,
          'difficulty': ['easy', 'medium', 'hard'][_random.nextInt(3)],
        });
      }
    }

    return lessonIds;
  }

  /// Seed classes
  Future<void> _seedClasses(List<String> userIds, List<String> lessonIds) async {
    final now = DateTime.now();

    for (int i = 0; i < _classNames.length; i++) {
      final className = _classNames[i];
      final teacherId = userIds[i % userIds.length];
      final teacherDoc = await _firestore.collection('users').doc(teacherId).get();
      final teacherName = teacherDoc.data()?['displayName'] ?? 'Giáo viên';

      // Random 5-15 members
      final memberCount = 5 + _random.nextInt(11);
      final availableUsers = userIds.where((id) => id != teacherId).toList()..shuffle(_random);
      final memberIds = availableUsers.take(memberCount).toList();

      // Random 2-4 lessons
      final classLessonCount = 2 + _random.nextInt(3);
      final shuffledLessons = List<String>.from(lessonIds)..shuffle(_random);
      final classLessonIds = shuffledLessons.take(classLessonCount).toList();

      final classId = 'seed_class_${i + 1}_${_generateId(6)}';

      await _firestore.collection('classes').doc(classId).set({
        'name': className,
        'description': 'Lớp học $className - Học tập hiệu quả cùng MicroQuest',
        'teacherId': teacherId,
        'teacherName': teacherName,
        'memberIds': memberIds,
        'lessonIds': classLessonIds,
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: 20 + _random.nextInt(40)))),
        'updatedAt': Timestamp.fromDate(now.subtract(Duration(days: _random.nextInt(7)))),
        'shareCode': _generateShareCode(),
      });
    }
  }


  /// Seed missions
  Future<void> _seedMissions() async {
    final now = DateTime.now();

    final missions = [
      {
        'title': 'Học 10 flashcard mỗi ngày',
        'description': 'Hoàn thành 10 flashcard trong ngày để nhận thưởng',
        'type': 'daily',
        'scope': 'global',
        'requirementType': 'flashcard_complete',
        'requirementValue': 10,
        'xpReward': 50,
        'streakEligible': true,
      },
      {
        'title': 'Hoàn thành 1 bài quiz',
        'description': 'Làm xong 1 bài quiz với điểm >= 80%',
        'type': 'daily',
        'scope': 'global',
        'requirementType': 'quiz_complete',
        'requirementValue': 1,
        'xpReward': 30,
        'streakEligible': true,
      },
      {
        'title': 'Streak 7 ngày liên tiếp',
        'description': 'Duy trì streak học tập 7 ngày liên tiếp',
        'type': 'one_time',
        'scope': 'global',
        'requirementType': 'streak_days',
        'requirementValue': 7,
        'xpReward': 200,
        'streakEligible': false,
      },
      {
        'title': 'Học 100 flashcard',
        'description': 'Hoàn thành tổng cộng 100 flashcard',
        'type': 'one_time',
        'scope': 'global',
        'requirementType': 'total_flashcards',
        'requirementValue': 100,
        'xpReward': 300,
        'streakEligible': false,
      },
      {
        'title': 'Đạt Level 5',
        'description': 'Nâng cấp lên Level 5',
        'type': 'one_time',
        'scope': 'global',
        'requirementType': 'reach_level',
        'requirementValue': 5,
        'xpReward': 150,
        'streakEligible': false,
      },
    ];

    for (int i = 0; i < missions.length; i++) {
      final mission = missions[i];
      final missionId = 'seed_mission_${i + 1}_${_generateId(6)}';

      await _firestore.collection('missions').doc(missionId).set({
        ...mission,
        'classIds': <String>[],
        'lessonIds': <String>[],
        'isActive': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 30))),
        'updatedAt': Timestamp.fromDate(now),
      });
    }
  }

  /// Xóa tất cả dữ liệu seed (có prefix 'seed_')
  Future<String> clearSeedData() async {
    try {
      int deletedCount = 0;

      // Xóa users
      final users = await _firestore.collection('users')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: 'seed_')
          .where(FieldPath.documentId, isLessThan: 'seed`')
          .get();
      for (final doc in users.docs) {
        await doc.reference.delete();
        deletedCount++;
      }

      // Xóa lessons và cards
      final lessons = await _firestore.collection('lessons')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: 'seed_')
          .where(FieldPath.documentId, isLessThan: 'seed`')
          .get();
      for (final doc in lessons.docs) {
        final cards = await doc.reference.collection('cards').get();
        for (final card in cards.docs) {
          await card.reference.delete();
        }
        await doc.reference.delete();
        deletedCount++;
      }

      // Xóa classes
      final classes = await _firestore.collection('classes')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: 'seed_')
          .where(FieldPath.documentId, isLessThan: 'seed`')
          .get();
      for (final doc in classes.docs) {
        await doc.reference.delete();
        deletedCount++;
      }

      // Xóa missions
      final missions = await _firestore.collection('missions')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: 'seed_')
          .where(FieldPath.documentId, isLessThan: 'seed`')
          .get();
      for (final doc in missions.docs) {
        await doc.reference.delete();
        deletedCount++;
      }

      return 'Đã xóa $deletedCount documents';
    } catch (e) {
      return 'Lỗi khi xóa: $e';
    }
  }

  // ============ Helper Methods ============

  String _generateId(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(length, (_) => chars[_random.nextInt(chars.length)]).join();
  }

  String _generateShareCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(6, (_) => chars[_random.nextInt(chars.length)]).join();
  }

  Map<String, dynamic> _generateAchievements() {
    final achievements = <String, dynamic>{};
    final possible = ['first_lesson', 'streak_3', 'streak_7', 'level_5', 'quiz_master'];
    possible.shuffle(_random);

    final count = _random.nextInt(4);
    for (int i = 0; i < count && i < possible.length; i++) {
      achievements[possible[i]] = Timestamp.fromDate(
        DateTime.now().subtract(Duration(days: _random.nextInt(30))),
      );
    }
    return achievements;
  }

  List<Map<String, String>> _getFlashcardsForTopic(List<String> tags) {
    if (tags.contains('education') || tags.contains('ielts')) {
      return List<Map<String, String>>.from(_flashcardSets['education']!);
    }
    if (tags.contains('business') || tags.contains('toeic')) {
      return List<Map<String, String>>.from(_flashcardSets['business']!);
    }
    if (tags.contains('grammar')) {
      return List<Map<String, String>>.from(_flashcardSets['grammar']!);
    }
    if (tags.contains('idioms')) {
      return List<Map<String, String>>.from(_flashcardSets['idioms']!);
    }
    return List<Map<String, String>>.from(_flashcardSets['general']!);
  }

  String _normalize(String str) {
    const withDia = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutDia = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    var result = str.toLowerCase();
    for (int i = 0; i < withDia.length; i++) {
      result = result.replaceAll(withDia[i], withoutDia[i]);
    }
    return result;
  }
}
