// ignore_for_file: avoid_print
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

/// Script tạo dữ liệu mẫu cho MicroQuest
/// Chạy: flutter run -t scripts/seed_data.dart
///
/// Dữ liệu sẽ được tạo:
/// - 20 users với XP, level, streak ngẫu nhiên
/// - 10 lessons với flashcards
/// - 5 classes với members và lessons
/// - 5 missions (daily + one-time)
/// - Level configs (1-50)

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final seeder = DataSeeder();
  await seeder.seedAll();
}

class DataSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Random _random = Random();

  // Vietnamese names for realistic data
  final List<String> _firstNames = [
    'Minh', 'Hùng', 'Dũng', 'Tuấn', 'Hoàng', 'Nam', 'Đức', 'Thành', 'Phong', 'Long',
    'Linh', 'Hương', 'Lan', 'Mai', 'Ngọc', 'Thảo', 'Hà', 'Trang', 'Yến', 'Hạnh',
  ];

  final List<String> _lastNames = [
    'Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng', 'Huỳnh', 'Phan', 'Vũ', 'Võ', 'Đặng',
    'Bùi', 'Đỗ', 'Hồ', 'Ngô', 'Dương', 'Lý', 'Đinh', 'Trương', 'Cao', 'Lương',
  ];

  // Lesson topics
  final List<Map<String, dynamic>> _lessonTopics = [
    {'title': 'Từ vựng IELTS - Chủ đề Education', 'tags': ['ielts', 'education', 'vocabulary']},
    {'title': 'Ngữ pháp tiếng Anh cơ bản', 'tags': ['grammar', 'english', 'basic']},
    {'title': 'Từ vựng TOEIC - Business', 'tags': ['toeic', 'business', 'vocabulary']},
    {'title': 'Idioms thông dụng', 'tags': ['idioms', 'english', 'advanced']},
    {'title': 'Phrasal Verbs hay gặp', 'tags': ['phrasal-verbs', 'english', 'intermediate']},
    {'title': 'Từ vựng IT - Programming', 'tags': ['it', 'programming', 'technical']},
    {'title': 'Từ vựng Y khoa cơ bản', 'tags': ['medical', 'vocabulary', 'health']},
    {'title': 'Tiếng Anh giao tiếp hàng ngày', 'tags': ['communication', 'daily', 'speaking']},
    {'title': 'Từ vựng IELTS - Environment', 'tags': ['ielts', 'environment', 'vocabulary']},
    {'title': 'Academic Writing Vocabulary', 'tags': ['academic', 'writing', 'advanced']},
  ];

  // Flashcard data by topic
  final Map<String, List<Map<String, String>>> _flashcardData = {
    'Từ vựng IELTS - Chủ đề Education': [
      {'front': 'curriculum', 'back': 'chương trình giảng dạy'},
      {'front': 'scholarship', 'back': 'học bổng'},
      {'front': 'tuition fee', 'back': 'học phí'},
      {'front': 'undergraduate', 'back': 'sinh viên đại học'},
      {'front': 'postgraduate', 'back': 'nghiên cứu sinh'},
      {'front': 'dissertation', 'back': 'luận văn'},
      {'front': 'semester', 'back': 'học kỳ'},
      {'front': 'enrollment', 'back': 'sự ghi danh'},
    ],
    'Ngữ pháp tiếng Anh cơ bản': [
      {'front': 'Present Simple', 'back': 'Thì hiện tại đơn - diễn tả thói quen, sự thật'},
      {'front': 'Past Simple', 'back': 'Thì quá khứ đơn - hành động đã xảy ra và kết thúc'},
      {'front': 'Present Continuous', 'back': 'Thì hiện tại tiếp diễn - đang xảy ra'},
      {'front': 'Future Simple', 'back': 'Thì tương lai đơn - will + V'},
      {'front': 'Present Perfect', 'back': 'Thì hiện tại hoàn thành - have/has + V3'},
    ],
  };

  // Class names
  final List<String> _classNames = [
    'Lớp IELTS 7.0 - K2024',
    'English Communication A1',
    'TOEIC 600+ Intensive',
    'Academic English Writing',
    'Business English Pro',
  ];

  /// Seed all data
  Future<void> seedAll() async {
    print('🚀 Bắt đầu tạo dữ liệu mẫu...\n');

    try {
      // 1. Seed level configs first
      await seedLevelConfigs();

      // 2. Seed users
      final userIds = await seedUsers(20);

      // 3. Seed lessons
      final lessonIds = await seedLessons(userIds);

      // 4. Seed classes
      await seedClasses(userIds, lessonIds);

      // 5. Seed missions
      await seedMissions();

      print('\n✅ Hoàn thành tạo dữ liệu mẫu!');
    } catch (e) {
      print('❌ Lỗi: $e');
    }
  }

  /// Seed level configurations
  Future<void> seedLevelConfigs() async {
    print('📊 Tạo cấu hình levels...');

    final batch = _firestore.batch();
    final levelsRef = _firestore.collection('levelConfigs');

    for (int level = 1; level <= 50; level++) {
      // XP formula: level^2 * 100
      final xpRequired = level * level * 100;
      final docRef = levelsRef.doc('level_$level');

      batch.set(docRef, {
        'level': level,
        'xpRequired': xpRequired,
      });
    }

    await batch.commit();
    print('   ✓ Đã tạo 50 level configs');
  }


  /// Seed users with realistic Vietnamese names
  Future<List<String>> seedUsers(int count) async {
    print('👥 Tạo $count users...');

    final List<String> userIds = [];
    final now = DateTime.now();

    for (int i = 0; i < count; i++) {
      final firstName = _firstNames[_random.nextInt(_firstNames.length)];
      final lastName = _lastNames[_random.nextInt(_lastNames.length)];
      final displayName = '$lastName $firstName';
      final email = '${_removeVietnameseTones(firstName.toLowerCase())}${_random.nextInt(1000)}@example.com';

      // Random stats
      final level = _random.nextInt(20) + 1; // 1-20
      final xp = level * level * 100 + _random.nextInt(level * 100);
      final streak = _random.nextInt(30); // 0-29
      final longestStreak = streak + _random.nextInt(20);
      final daysAgo = _random.nextInt(7); // Last active 0-6 days ago

      final userId = 'user_${i + 1}_${_generateId(6)}';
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
        'savedLessons': [],
        'role': i == 0 ? 'admin' : 'user', // First user is admin
      });

      print('   ✓ User ${i + 1}: $displayName (Level $level, ${xp}XP)');
    }

    return userIds;
  }

  /// Seed lessons with flashcards
  Future<List<String>> seedLessons(List<String> userIds) async {
    print('📚 Tạo lessons...');

    final List<String> lessonIds = [];
    final now = DateTime.now();

    for (int i = 0; i < _lessonTopics.length; i++) {
      final topic = _lessonTopics[i];
      final creatorId = userIds[_random.nextInt(userIds.length)];
      final lessonId = 'lesson_${i + 1}_${_generateId(6)}';
      lessonIds.add(lessonId);

      // Get flashcards for this topic or generate generic ones
      final flashcards = _flashcardData[topic['title']] ?? _generateGenericFlashcards(8);

      // Create lesson document
      await _firestore.collection('lessons').doc(lessonId).set({
        'title': topic['title'],
        'description': 'Bộ flashcard ${topic['title']} giúp bạn học hiệu quả hơn.',
        'creatorId': creatorId,
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: _random.nextInt(30)))),
        'updatedAt': Timestamp.fromDate(now.subtract(Duration(days: _random.nextInt(7)))),
        'totalCards': flashcards.length,
        'studyCount': _random.nextInt(100) + 10,
        'tags': topic['tags'],
        'shareCode': _generateShareCode(),
      });

      // Create flashcards subcollection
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

      print('   ✓ Lesson ${i + 1}: ${topic['title']} (${flashcards.length} cards)');
    }

    return lessonIds;
  }

  /// Seed classes
  Future<void> seedClasses(List<String> userIds, List<String> lessonIds) async {
    print('🏫 Tạo classes...');

    final now = DateTime.now();

    for (int i = 0; i < _classNames.length; i++) {
      final className = _classNames[i];
      final teacherId = userIds[i % userIds.length];
      final teacherDoc = await _firestore.collection('users').doc(teacherId).get();
      final teacherName = teacherDoc.data()?['displayName'] ?? 'Unknown';

      // Random members (5-15 students)
      final memberCount = 5 + _random.nextInt(11);
      final memberIds = <String>[];
      final availableUsers = userIds.where((id) => id != teacherId).toList();
      availableUsers.shuffle(_random);
      memberIds.addAll(availableUsers.take(memberCount));

      // Random lessons (2-4 lessons per class)
      final classLessonCount = 2 + _random.nextInt(3);
      final classLessonIds = <String>[];
      final shuffledLessons = List<String>.from(lessonIds)..shuffle(_random);
      classLessonIds.addAll(shuffledLessons.take(classLessonCount));

      final classId = 'class_${i + 1}_${_generateId(6)}';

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

      print('   ✓ Class ${i + 1}: $className ($memberCount members, $classLessonCount lessons)');
    }
  }


  /// Seed missions
  Future<void> seedMissions() async {
    print('🎯 Tạo missions...');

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
      final missionId = 'mission_${i + 1}_${_generateId(6)}';

      await _firestore.collection('missions').doc(missionId).set({
        ...mission,
        'classIds': <String>[],
        'lessonIds': <String>[],
        'isActive': true,
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: 30))),
        'updatedAt': Timestamp.fromDate(now),
      });

      print('   ✓ Mission ${i + 1}: ${mission['title']}');
    }
  }

  // ============ Helper Methods ============

  /// Generate random ID
  String _generateId(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(length, (_) => chars[_random.nextInt(chars.length)]).join();
  }

  /// Generate share code (6 uppercase letters/numbers)
  String _generateShareCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(6, (_) => chars[_random.nextInt(chars.length)]).join();
  }

  /// Generate random achievements
  Map<String, dynamic> _generateAchievements() {
    final achievements = <String, dynamic>{};
    final possibleAchievements = [
      'first_lesson',
      'streak_3',
      'streak_7',
      'level_5',
      'level_10',
      'quiz_master',
      'flashcard_100',
    ];

    // Randomly add 0-3 achievements
    final count = _random.nextInt(4);
    possibleAchievements.shuffle(_random);

    for (int i = 0; i < count && i < possibleAchievements.length; i++) {
      achievements[possibleAchievements[i]] = Timestamp.fromDate(
        DateTime.now().subtract(Duration(days: _random.nextInt(30))),
      );
    }

    return achievements;
  }

  /// Generate generic flashcards
  List<Map<String, String>> _generateGenericFlashcards(int count) {
    final words = [
      {'front': 'accomplish', 'back': 'hoàn thành, đạt được'},
      {'front': 'acquire', 'back': 'có được, thu được'},
      {'front': 'adequate', 'back': 'đầy đủ, thích đáng'},
      {'front': 'analyze', 'back': 'phân tích'},
      {'front': 'approach', 'back': 'tiếp cận, phương pháp'},
      {'front': 'appropriate', 'back': 'thích hợp, phù hợp'},
      {'front': 'assess', 'back': 'đánh giá'},
      {'front': 'assume', 'back': 'giả định, cho rằng'},
      {'front': 'benefit', 'back': 'lợi ích'},
      {'front': 'concept', 'back': 'khái niệm'},
    ];

    words.shuffle(_random);
    return words.take(count).toList();
  }

  /// Remove Vietnamese tones for email generation
  String _removeVietnameseTones(String str) {
    final withDia = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    final withoutDia = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

    for (int i = 0; i < withDia.length; i++) {
      str = str.replaceAll(withDia[i], withoutDia[i]);
    }
    return str;
  }
}
