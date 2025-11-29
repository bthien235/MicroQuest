import 'package:flutter_test/flutter_test.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/repositories/lesson_repository.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/core/errors/app_exception.dart';

/// Mock Repository for testing Provider state transitions
class MockLessonRepository implements LessonRepository {
  bool shouldSucceed = true;
  bool shouldThrowError = false;
  Duration delay = Duration.zero;
  String errorMessage = 'Test error';

  AppException _createException() => DataException(errorMessage);

  List<LessonModel> mockLessons = [
    LessonModel(
      id: 'test-1',
      title: 'Test Lesson 1',
      description: 'Description 1',
      creatorId: 'user-1',
      isPublic: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      totalCards: 10,
      studyCount: 5,
      tags: ['test'],
    ),
  ];

  @override
  Future<List<LessonModel>> getAllLessons() async {
    await Future.delayed(delay);
    if (shouldThrowError) {
      throw _createException();
    }
    return shouldSucceed ? mockLessons : [];
  }

  @override
  Future<List<LessonModel>> getPublicLessons() async {
    await Future.delayed(delay);
    if (shouldThrowError) {
      throw _createException();
    }
    return shouldSucceed ? mockLessons : [];
  }

  @override
  Future<List<LessonModel>> getLessonsByCreator(String creatorId) async {
    await Future.delayed(delay);
    if (shouldThrowError) {
      throw _createException();
    }
    return shouldSucceed ? mockLessons : [];
  }

  @override
  Future<List<LessonModel>> searchLessons(String searchTerm) async {
    await Future.delayed(delay);
    if (shouldThrowError) {
      throw _createException();
    }
    return shouldSucceed ? mockLessons : [];
  }

  @override
  Future<LessonModel?> getLessonById(String lessonId) async {
    await Future.delayed(delay);
    if (shouldThrowError) {
      throw _createException();
    }
    return shouldSucceed ? mockLessons.first : null;
  }

  @override
  Future<String> createLesson({
    required String title,
    required String description,
    required String creatorId,
    required bool isPublic,
    required List<String> tags,
  }) async {
    await Future.delayed(delay);
    if (shouldThrowError) {
      throw _createException();
    }
    return shouldSucceed
        ? 'new-lesson-id'
        : throw DataException('Failed to create');
  }

  @override
  Future<void> updateLesson({
    required String lessonId,
    required String title,
    required String description,
    required bool isPublic,
    required List<String> tags,
  }) async {
    await Future.delayed(delay);
    if (shouldThrowError) {
      throw _createException();
    }
    if (!shouldSucceed) {
      throw DataException('Failed to update');
    }
  }

  @override
  Future<void> deleteLesson(String lessonId) async {
    await Future.delayed(delay);
    if (shouldThrowError) {
      throw _createException();
    }
    if (!shouldSucceed) {
      throw DataException('Failed to delete');
    }
  }

  // Implement other required methods with minimal implementation
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Provider State Transitions - Property Tests', () {
    late LessonProvider provider;
    late MockLessonRepository mockRepository;

    setUp(() {
      mockRepository = MockLessonRepository();
      provider = LessonProvider(mockRepository);
    });

    tearDown(() {
      provider.dispose();
    });

    /// **Feature: clean-architecture-refactor, Property 1: Provider state transitions**
    /// **Validates: Requirements 4.1, 4.3, 11.2, 11.3, 11.4**
    ///
    /// Property: For any Provider async operation, when the operation starts,
    /// the state SHALL transition to loading; when it completes successfully,
    /// the state SHALL transition to success with data; when it fails,
    /// the state SHALL transition to error with message.
    test('Property 1: State transitions idle → loading → success', () async {
      // Setup: Configure mock to succeed
      mockRepository.shouldSucceed = true;
      mockRepository.shouldThrowError = false;
      mockRepository.delay = const Duration(milliseconds: 50);

      // Track state changes
      List<bool> loadingStates = [];
      List<String?> errorStates = [];
      List<int> lessonCounts = [];

      provider.addListener(() {
        loadingStates.add(provider.isLoading);
        errorStates.add(provider.errorMessage);
        lessonCounts.add(provider.lessons.length);
      });

      // Initial state: idle (not loading, no error)
      expect(
        provider.isLoading,
        false,
        reason: 'Initial state should not be loading',
      );
      expect(
        provider.errorMessage,
        null,
        reason: 'Initial state should have no error',
      );
      expect(
        provider.lessons,
        isEmpty,
        reason: 'Initial state should have no lessons',
      );

      // Execute operation
      final future = provider.fetchLessons();

      // During operation: should be loading
      await Future.delayed(const Duration(milliseconds: 10));
      expect(
        provider.isLoading,
        true,
        reason: 'Should be loading during operation',
      );
      expect(
        provider.errorMessage,
        null,
        reason: 'Should have no error during loading',
      );

      // Wait for completion
      await future;

      // After success: should not be loading, should have data, no error
      expect(
        provider.isLoading,
        false,
        reason: 'Should not be loading after success',
      );
      expect(
        provider.errorMessage,
        null,
        reason: 'Should have no error after success',
      );
      expect(
        provider.lessons,
        isNotEmpty,
        reason: 'Should have lessons after success',
      );
      expect(
        provider.lessons.length,
        1,
        reason: 'Should have exactly 1 lesson',
      );

      // Verify state transition sequence
      expect(
        loadingStates,
        contains(true),
        reason: 'Should have transitioned to loading',
      );
      expect(
        loadingStates.last,
        false,
        reason: 'Final state should not be loading',
      );
      expect(
        errorStates.every((e) => e == null),
        true,
        reason: 'Should never have error in success path',
      );
      expect(lessonCounts.last, 1, reason: 'Final state should have 1 lesson');
    });

    test('Property 1: State transitions idle → loading → error', () async {
      // Setup: Configure mock to fail
      mockRepository.shouldSucceed = true;
      mockRepository.shouldThrowError = true;
      mockRepository.errorMessage = 'Test error message';
      mockRepository.delay = const Duration(milliseconds: 50);

      // Track state changes
      List<bool> loadingStates = [];
      List<String?> errorStates = [];

      provider.addListener(() {
        loadingStates.add(provider.isLoading);
        errorStates.add(provider.errorMessage);
      });

      // Initial state: idle
      expect(
        provider.isLoading,
        false,
        reason: 'Initial state should not be loading',
      );
      expect(
        provider.errorMessage,
        null,
        reason: 'Initial state should have no error',
      );

      // Execute operation
      final future = provider.fetchLessons();

      // During operation: should be loading
      await Future.delayed(const Duration(milliseconds: 10));
      expect(
        provider.isLoading,
        true,
        reason: 'Should be loading during operation',
      );

      // Wait for completion
      await future;

      // After error: should not be loading, should have error message
      expect(
        provider.isLoading,
        false,
        reason: 'Should not be loading after error',
      );
      expect(
        provider.errorMessage,
        isNotNull,
        reason: 'Should have error message after error',
      );
      expect(
        provider.errorMessage,
        contains('Test error'),
        reason: 'Error message should match thrown error',
      );
      expect(
        provider.lessons,
        isEmpty,
        reason: 'Should have no lessons after error',
      );

      // Verify state transition sequence
      expect(
        loadingStates,
        contains(true),
        reason: 'Should have transitioned to loading',
      );
      expect(
        loadingStates.last,
        false,
        reason: 'Final state should not be loading',
      );
      expect(
        errorStates.last,
        isNotNull,
        reason: 'Final state should have error',
      );
    });

    test(
      'Property 1: Multiple operations maintain correct state transitions',
      () async {
        // Test that multiple sequential operations each follow the correct state transitions

        // Operation 1: Success
        mockRepository.shouldThrowError = false;
        mockRepository.delay = const Duration(milliseconds: 20);

        await provider.fetchLessons();

        expect(provider.isLoading, false);
        expect(provider.errorMessage, null);
        expect(provider.lessons.length, 1);

        // Operation 2: Error
        mockRepository.shouldThrowError = true;
        mockRepository.errorMessage = 'Second error';

        await provider.fetchPublicLessons();

        expect(provider.isLoading, false);
        expect(provider.errorMessage, isNotNull);
        expect(provider.errorMessage, contains('Second error'));

        // Operation 3: Success again (should clear error)
        mockRepository.shouldThrowError = false;

        await provider.fetchLessons();

        expect(provider.isLoading, false);
        expect(provider.errorMessage, null);
        expect(provider.lessons.length, 1);
      },
    );

    test('Property 1: Listeners are notified on state changes', () async {
      // Track number of notifications
      int notificationCount = 0;

      provider.addListener(() {
        notificationCount++;
      });

      // Execute operation
      mockRepository.delay = const Duration(milliseconds: 30);
      await provider.fetchLessons();

      // Should have been notified at least twice:
      // 1. When loading starts
      // 2. When loading completes
      expect(
        notificationCount,
        greaterThanOrEqualTo(2),
        reason: 'Listeners should be notified at least twice (start and end)',
      );
    });

    test('Property 1: Create operation follows state transitions', () async {
      // Test that create operations also follow the same state pattern
      mockRepository.shouldThrowError = false;
      mockRepository.delay = const Duration(milliseconds: 30);

      List<bool> loadingStates = [];
      provider.addListener(() {
        loadingStates.add(provider.isLoading);
      });

      // Initial state
      expect(provider.isLoading, false);
      expect(provider.errorMessage, null);

      // Execute create
      final result = await provider.createLesson(
        title: 'New Lesson',
        description: 'Description',
        creatorId: 'user-1',
        isPublic: true,
        tags: ['test'],
      );

      // After success
      expect(result, true, reason: 'Create should succeed');
      expect(
        provider.isLoading,
        false,
        reason: 'Should not be loading after create',
      );
      expect(
        provider.errorMessage,
        null,
        reason: 'Should have no error after successful create',
      );
      expect(
        loadingStates,
        contains(true),
        reason: 'Should have been loading during create',
      );
    });

    test(
      'Property 1: Delete operation follows state transitions on error',
      () async {
        // Test delete with error
        mockRepository.shouldThrowError = true;
        mockRepository.errorMessage = 'Delete failed';
        mockRepository.delay = const Duration(milliseconds: 30);

        // Initial state
        expect(provider.isLoading, false);
        expect(provider.errorMessage, null);

        // Execute delete
        final result = await provider.deleteLesson('test-id');

        // After error
        expect(result, false, reason: 'Delete should fail');
        expect(
          provider.isLoading,
          false,
          reason: 'Should not be loading after error',
        );
        expect(
          provider.errorMessage,
          isNotNull,
          reason: 'Should have error after failed delete',
        );
        expect(
          provider.errorMessage,
          contains('Delete failed'),
          reason: 'Error message should match',
        );
      },
    );

    test('Property 1: Concurrent operations handle state correctly', () async {
      // Test that concurrent operations don't interfere with each other's state
      mockRepository.delay = const Duration(milliseconds: 50);
      mockRepository.shouldThrowError = false;

      // Start two operations concurrently
      final future1 = provider.fetchLessons();
      final future2 = provider.fetchPublicLessons();

      // Both should complete successfully
      await Future.wait([future1, future2]);

      // Final state should be consistent
      expect(
        provider.isLoading,
        false,
        reason: 'Should not be loading after all operations complete',
      );
      expect(
        provider.errorMessage,
        null,
        reason: 'Should have no error after successful operations',
      );
    });

    test('Property 1: State persists correctly between operations', () async {
      // Test that state from one operation doesn't leak into the next

      // Operation 1: Success with data
      mockRepository.shouldThrowError = false;
      await provider.fetchLessons();

      final firstLessonCount = provider.lessons.length;
      expect(firstLessonCount, 1);
      expect(provider.errorMessage, null);

      // Operation 2: Error
      mockRepository.shouldThrowError = true;
      mockRepository.errorMessage = 'Network error';
      await provider.fetchPublicLessons();

      // Lessons from first operation should still be there
      expect(
        provider.lessons.length,
        firstLessonCount,
        reason: 'Previous successful data should persist',
      );
      expect(
        provider.errorMessage,
        isNotNull,
        reason: 'Error from second operation should be set',
      );

      // Operation 3: Success again
      mockRepository.shouldThrowError = false;
      await provider.fetchLessons();

      // Error should be cleared
      expect(
        provider.errorMessage,
        null,
        reason: 'Error should be cleared after successful operation',
      );
    });
  });
}
