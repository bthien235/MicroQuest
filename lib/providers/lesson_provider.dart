import '../repositories/lesson_repository.dart';
import '../models/lesson_model.dart';
import '../models/card_model.dart';
import 'base/base_provider.dart';

/// Provider for lesson state management
/// Extends BaseProvider for consistent state handling
class LessonProvider extends BaseProvider {
  final LessonRepository _lessonRepository;

  List<LessonModel> _lessons = [];
  List<LessonModel> _publicLessons = [];
  List<LessonModel> _userLessons = [];
  List<LessonModel> _searchResults = [];
  List<LessonModel> _classLessons = [];

  bool _isLoading = false;
  bool _isLoadingClassLessons = false;
  String? _errorMessage;

  // Getters
  List<LessonModel> get lessons => _lessons;
  List<LessonModel> get publicLessons => _publicLessons;
  List<LessonModel> get userLessons => _userLessons;
  List<LessonModel> get searchResults => _searchResults;
  List<LessonModel> get classLessons => _classLessons;

  bool get isLoading => _isLoading;
  bool get isLoadingClassLessons => _isLoadingClassLessons;
  String? get errorMessage => _errorMessage;

  // Constructor
  LessonProvider(this._lessonRepository);

  /// Fetch all lessons
  Future<void> fetchLessons() async {
    await executeWithLoadingState(
      () => _lessonRepository.getAllLessons(),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (lessons) {
        _lessons = lessons;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Fetch public lessons
  Future<void> fetchPublicLessons() async {
    await executeWithLoadingState(
      () => _lessonRepository.getPublicLessons(),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (lessons) {
        _publicLessons = lessons;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Fetch lessons by creator
  Future<void> fetchLessonsByCreator(String creatorId) async {
    await executeWithLoadingState(
      () => _lessonRepository.getLessonsByCreator(creatorId),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (lessons) {
        _userLessons = lessons;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Search lessons
  Future<void> searchLessons(String searchTerm) async {
    await executeWithLoadingState(
      () => _lessonRepository.searchLessons(searchTerm),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (lessons) {
        _searchResults = lessons;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Get lesson by ID
  Future<LessonModel?> getLessonById(String lessonId) async {
    return await executeWithLoading<LessonModel?>(
      () => _lessonRepository.getLessonById(lessonId),
      onError: (error) {
        _errorMessage = error;
        notifyListeners();
      },
    );
  }

  /// Create new lesson
  Future<bool> createLesson({
    required String title,
    required String description,
    required String creatorId,
    required bool isPublic,
    required List<String> tags,
  }) async {
    final result = await executeWithLoadingState(
      () => _lessonRepository.createLesson(
        title: title,
        description: description,
        creatorId: creatorId,
        isPublic: isPublic,
        tags: tags,
      ),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) => _errorMessage = null,
      onError: (error) => _errorMessage = error,
    );

    if (result != null) {
      // Refresh the lessons list
      await fetchLessonsByCreator(creatorId);
      return true;
    }

    return false;
  }

  /// Create new lesson with cards
  Future<bool> createLessonWithCards({
    required String title,
    required String description,
    required String creatorId,
    required bool isPublic,
    required List<String> tags,
    required List<CardModel> cards,
  }) async {
    bool success = false;

    await executeWithLoadingState<void>(
      () async {
        // 1. Create the lesson
        final lessonId = await _lessonRepository.createLesson(
          title: title,
          description: description,
          creatorId: creatorId,
          isPublic: isPublic,
          tags: tags,
        );

        // 2. Add cards to the lesson
        if (cards.isNotEmpty) {
          await _lessonRepository.addCards(lessonId, cards);
        }
      },
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    if (success) {
      // Refresh the lessons list
      await fetchLessonsByCreator(creatorId);
    }

    return success;
  }

  /// Get cards for a lesson
  Future<List<CardModel>> getCards(String lessonId) async {
    final result = await executeWithLoading(
      () => _lessonRepository.getCards(lessonId),
      onError: (error) => _errorMessage = error,
    );

    return result ?? [];
  }

  /// Update lesson
  Future<bool> updateLesson({
    required String lessonId,
    required String title,
    required String description,
    required bool isPublic,
    required List<String> tags,
  }) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _lessonRepository.updateLesson(
        lessonId: lessonId,
        title: title,
        description: description,
        isPublic: isPublic,
        tags: tags,
      ),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    if (success) {
      await fetchLessons();
    }

    return success;
  }

  /// Update lesson with cards
  Future<bool> updateLessonWithCards({
    required String lessonId,
    required String title,
    required String description,
    required bool isPublic,
    required List<String> tags,
    required List<CardModel> cards,
  }) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _lessonRepository.updateLessonWithCards(
        lessonId: lessonId,
        title: title,
        description: description,
        isPublic: isPublic,
        tags: tags,
        cards: cards,
      ),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    if (success) {
      await fetchLessons();
    }

    return success;
  }

  /// Delete lesson
  Future<bool> deleteLesson(String lessonId) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _lessonRepository.deleteLesson(lessonId),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        // Remove from local lists
        _lessons.removeWhere((lesson) => lesson.id == lessonId);
        _publicLessons.removeWhere((lesson) => lesson.id == lessonId);
        _userLessons.removeWhere((lesson) => lesson.id == lessonId);
        _searchResults.removeWhere((lesson) => lesson.id == lessonId);
        _classLessons.removeWhere((lesson) => lesson.id == lessonId);
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Increment study count
  Future<void> incrementStudyCount(String lessonId) async {
    await executeWithLoading(
      () => _lessonRepository.incrementStudyCount(lessonId),
      onError: (error) => _errorMessage = error,
    );
  }

  /// Fetch lessons by IDs
  Future<void> fetchLessonsByIds(List<String> lessonIds) async {
    await executeWithLoadingState(
      () => _lessonRepository.getLessonsByIds(lessonIds),
      onStart: () => _isLoadingClassLessons = true,
      onComplete: () => _isLoadingClassLessons = false,
      onSuccess: (lessons) {
        _classLessons = lessons;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Share lesson - generates a share code
  Future<String?> shareLesson(String lessonId) async {
    return await executeWithLoading(
      () => _lessonRepository.generateShareCode(lessonId),
      onError: (error) => _errorMessage = error,
    );
  }

  /// Get lesson by share code
  Future<LessonModel?> getLessonByShareCode(String code) async {
    final lessonId = await executeWithLoading(
      () => _lessonRepository.getLessonByShareCode(code),
      onError: (error) => _errorMessage = error,
    );

    if (lessonId == null) {
      _errorMessage = 'Mã chia sẻ không hợp lệ hoặc đã hết hạn';
      notifyListeners();
      return null;
    }

    return await getLessonById(lessonId);
  }

  /// Refresh all lessons
  Future<void> refreshAllLessons() async {
    await fetchLessons();
  }

  /// Clear search results
  void clearSearchResults() {
    _searchResults = [];
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void clearState() {
    _lessons = [];
    _publicLessons = [];
    _userLessons = [];
    _searchResults = [];
    _classLessons = [];
    _isLoading = false;
    _isLoadingClassLessons = false;
    _errorMessage = null;
    notifyListeners();
  }
}
