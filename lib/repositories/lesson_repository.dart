import 'package:firebase_core/firebase_core.dart';

import '../api/lesson_api.dart';
import '../api/code_generator_api.dart';
import '../models/lesson_model.dart';
import '../models/card_model.dart';
import 'mappers/lesson_mapper.dart';
import 'validators/lesson_validator.dart';
import '../core/errors/error_handler.dart';
import '../core/errors/app_exception.dart';

/// Repository for lesson operations
/// Contains business logic and validation
/// No Firebase imports - uses DTOs from API layer
class LessonRepository {
  final LessonApi _lessonApi;
  final CodeGeneratorApi _codeGeneratorApi;

  LessonRepository(this._lessonApi, {CodeGeneratorApi? codeGeneratorApi})
      : _codeGeneratorApi = codeGeneratorApi ?? CodeGeneratorApi();

  /// Get all lessons
  Future<List<LessonModel>> getAllLessons() async {
    try {
      final lessonListDto = await _lessonApi.getAllLessons();
      return lessonListDto.lessons
          .map((dto) => LessonMapper.fromDto(dto))
          .toList();
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Get lesson by ID
  Future<LessonModel?> getLessonById(String lessonId) async {
    try {
      LessonValidator.validateLessonId(lessonId);

      final lessonDto = await _lessonApi.getLessonById(lessonId);

      // Check if lesson exists (id will be empty if not found)
      if (lessonDto.id.isEmpty) {
        return null;
      }

      return LessonMapper.fromDto(lessonDto);
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Get public lessons
  Future<List<LessonModel>> getPublicLessons() async {
    try {
      final lessonListDto = await _lessonApi.getPublicLessons();
      return lessonListDto.lessons
          .map((dto) => LessonMapper.fromDto(dto))
          .toList();
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Get lessons by creator
  Future<List<LessonModel>> getLessonsByCreator(String creatorId) async {
    try {
      LessonValidator.validateCreatorId(creatorId);

      final lessonListDto = await _lessonApi.getLessonsByCreator(creatorId);
      return lessonListDto.lessons
          .map((dto) => LessonMapper.fromDto(dto))
          .toList();
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Create new lesson
  Future<String> createLesson({
    required String title,
    required String description,
    required String creatorId,
    required bool isPublic,
    required List<String> tags,
  }) async {
    try {
      // Validate input
      LessonValidator.validateCreateLesson(title: title, creatorId: creatorId);

      final lessonData = {
        'title': title,
        'description': description,
        'creatorId': creatorId,
        'isPublic': isPublic,
        'tags': tags,
        'totalCards': 0,
      };

      return await _lessonApi.createLesson(lessonData);
    } on ValidationException {
      rethrow; // Re-throw validation errors as-is
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Update lesson
  Future<void> updateLesson({
    required String lessonId,
    required String title,
    required String description,
    required bool isPublic,
    required List<String> tags,
  }) async {
    try {
      // Validate input
      LessonValidator.validateUpdateLesson(lessonId: lessonId, title: title);

      final lessonData = {
        'title': title,
        'description': description,
        'isPublic': isPublic,
        'tags': tags,
      };

      await _lessonApi.updateLesson(lessonId, lessonData);
    } on ValidationException {
      rethrow; // Re-throw validation errors as-is
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Delete lesson
  Future<void> deleteLesson(String lessonId) async {
    try {
      LessonValidator.validateLessonId(lessonId);
      await _lessonApi.deleteLesson(lessonId);
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Increment study count
  Future<void> incrementStudyCount(String lessonId) async {
    try {
      LessonValidator.validateLessonId(lessonId);
      await _lessonApi.incrementStudyCount(lessonId);
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Search lessons
  Future<List<LessonModel>> searchLessons(String searchTerm) async {
    try {
      if (searchTerm.isEmpty) {
        return [];
      }

      final lessonListDto = await _lessonApi.searchLessons(searchTerm);
      return lessonListDto.lessons
          .map((dto) => LessonMapper.fromDto(dto))
          .toList();
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Get lessons by list of IDs
  Future<List<LessonModel>> getLessonsByIds(List<String> lessonIds) async {
    try {
      if (lessonIds.isEmpty) {
        return [];
      }

      final lessonListDto = await _lessonApi.getLessonsByIds(lessonIds);
      return lessonListDto.lessons
          .map((dto) => LessonMapper.fromDto(dto))
          .toList();
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  // ============ Card Management ============

  /// Get cards for a lesson
  Future<List<CardModel>> getCards(String lessonId) async {
    try {
      LessonValidator.validateLessonId(lessonId);

      final cardListDto = await _lessonApi.getCards(lessonId);
      return cardListDto.cards
          .map((dto) => LessonMapper.cardFromDto(dto))
          .toList();
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Add cards to a lesson
  Future<void> addCards(String lessonId, List<CardModel> cards) async {
    try {
      LessonValidator.validateLessonId(lessonId);

      final cardsData = cards.map((card) => card.toJson()).toList();
      await _lessonApi.addCards(lessonId, cardsData);
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Update a card
  Future<void> updateCard(String lessonId, CardModel card) async {
    try {
      LessonValidator.validateLessonId(lessonId);
      await _lessonApi.updateCard(lessonId, card.id, card.toJson());
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Delete a card
  Future<void> deleteCard(String lessonId, String cardId) async {
    try {
      LessonValidator.validateLessonId(lessonId);
      await _lessonApi.deleteCard(lessonId, cardId);
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Update lesson with cards (complete replacement)
  Future<void> updateLessonWithCards({
    required String lessonId,
    required String title,
    required String description,
    required bool isPublic,
    required List<String> tags,
    required List<CardModel> cards,
  }) async {
    try {
      // Validate input
      LessonValidator.validateUpdateLesson(lessonId: lessonId, title: title);

      final lessonData = {
        'title': title,
        'description': description,
        'isPublic': isPublic,
        'tags': tags,
      };

      final cardsData = cards.map((card) => card.toJson()).toList();
      await _lessonApi.updateLessonWithCards(lessonId, lessonData, cardsData);
    } on ValidationException {
      rethrow; // Re-throw validation errors as-is
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Generate share code for a lesson
  /// Sử dụng CodeGeneratorApi để đảm bảo mã unique trên toàn hệ thống
  Future<String> generateShareCode(String lessonId) async {
    try {
      LessonValidator.validateLessonId(lessonId);
      
      // Sinh mã unique trên toàn hệ thống
      final uniqueCode = await _codeGeneratorApi.generateUniqueCode();
      
      // Lưu mã vào lesson
      return await _lessonApi.generateShareCode(lessonId, uniqueCode: uniqueCode);
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }

  /// Get lesson by share code
  Future<String?> getLessonByShareCode(String code) async {
    try {
      return await _lessonApi.getLessonByShareCode(code);
    } on FirebaseException catch (e) {
      throw DataException(ErrorHandler.handleFirestoreError(e));
    } catch (e) {
      throw DataException(ErrorHandler.handleGenericError(e));
    }
  }
}
