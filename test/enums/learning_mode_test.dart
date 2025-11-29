import 'package:flutter_test/flutter_test.dart';
import 'package:microquest/models/enums/learning_mode.dart';

void main() {
  group('LearningMode Enum Tests', () {
    test('toJson returns correct string values', () {
      expect(LearningMode.flashcard.toJson(), 'flashcard');
      expect(LearningMode.learn.toJson(), 'learn');
      expect(LearningMode.test.toJson(), 'test');
      expect(LearningMode.match.toJson(), 'match');
      expect(LearningMode.blast.toJson(), 'blast');
    });

    test('fromJson returns correct enum values', () {
      expect(
        LearningModeExtension.fromJson('flashcard'),
        LearningMode.flashcard,
      );
      expect(LearningModeExtension.fromJson('learn'), LearningMode.learn);
      expect(LearningModeExtension.fromJson('test'), LearningMode.test);
      expect(LearningModeExtension.fromJson('match'), LearningMode.match);
      expect(LearningModeExtension.fromJson('blast'), LearningMode.blast);
    });

    test('fromJson is case insensitive', () {
      expect(
        LearningModeExtension.fromJson('FLASHCARD'),
        LearningMode.flashcard,
      );
      expect(LearningModeExtension.fromJson('Learn'), LearningMode.learn);
      expect(LearningModeExtension.fromJson('TEST'), LearningMode.test);
    });

    test('fromJson throws on invalid input', () {
      expect(
        () => LearningModeExtension.fromJson('invalid'),
        throwsArgumentError,
      );
    });

    test('displayName returns correct Vietnamese names', () {
      expect(LearningMode.flashcard.displayName, 'Thẻ ghi nhớ');
      expect(LearningMode.learn.displayName, 'Học');
      expect(LearningMode.test.displayName, 'Kiểm tra');
      expect(LearningMode.match.displayName, 'Ghép thẻ');
      expect(LearningMode.blast.displayName, 'Blast');
    });

    test('fromDisplayName returns correct enum values', () {
      expect(
        LearningModeExtension.fromDisplayName('Thẻ ghi nhớ'),
        LearningMode.flashcard,
      );
      expect(LearningModeExtension.fromDisplayName('Học'), LearningMode.learn);
      expect(
        LearningModeExtension.fromDisplayName('Kiểm tra'),
        LearningMode.test,
      );
      expect(
        LearningModeExtension.fromDisplayName('Ghép thẻ'),
        LearningMode.match,
      );
      expect(
        LearningModeExtension.fromDisplayName('Blast'),
        LearningMode.blast,
      );
    });

    test('fromDisplayName throws on invalid input', () {
      expect(
        () => LearningModeExtension.fromDisplayName('Invalid'),
        throwsArgumentError,
      );
    });

    test('description returns correct descriptions', () {
      expect(LearningMode.flashcard.description, 'Lật thẻ để học từ vựng');
      expect(LearningMode.learn.description, 'Học với câu hỏi trắc nghiệm');
      expect(LearningMode.test.description, 'Kiểm tra kiến thức của bạn');
      expect(LearningMode.match.description, 'Ghép từ với nghĩa đúng');
      expect(LearningMode.blast.description, 'Chơi game để ghi nhớ');
    });

    test('all enum values have valid properties', () {
      for (final mode in LearningMode.values) {
        expect(mode.toJson(), isNotEmpty);
        expect(mode.displayName, isNotEmpty);
        expect(mode.description, isNotEmpty);
        expect(mode.iconCodePoint, greaterThan(0));
        expect(mode.colorValue, greaterThan(0));
      }
    });
  });
}
