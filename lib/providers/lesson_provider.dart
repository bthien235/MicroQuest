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
  List<LessonModel> _savedLessons = []; // Lessons joined by share code
  List<String> _savedLessonIds = []; // IDs of saved lessons (persisted locally)

  bool _isLoading = false;
  bool _isLoadingClassLessons = false;
  String? _errorMessage;

  // Getters
  List<LessonModel> get lessons => _lessons;
  List<LessonModel> get publicLessons => _publicLessons;
  List<LessonModel> get userLessons => _userLessons;
  List<LessonModel> get searchResults => _searchResults;
  List<LessonModel> get classLessons => _classLessons;
  List<LessonModel> get savedLessons => _savedLessons;
  List<String> get savedLessonIds => _savedLessonIds;

  bool get isLoading => _isLoading;
  bool get isLoadingClassLessons => _isLoadingClassLessons;
  String? get errorMessage => _errorMessage;

  /// Get filtered lessons based on filter type
  /// Handles deduplication automatically
  List<LessonModel> getFilteredLessons(
    String filter, {
    String? searchQuery,
    String? sortBy,
  }) {
    List<LessonModel> lessons;

    switch (filter) {
      case 'mine':
        lessons = _userLessons;
        break;
      case 'saved':
        lessons = _savedLessons;
        break;
      case 'all':
        // Combine user lessons and saved lessons, remove duplicates
        final Set<String> uniqueIds = {};
        final List<LessonModel> allLessons = [];

        for (var lesson in _userLessons) {
          if (!uniqueIds.contains(lesson.id)) {
            uniqueIds.add(lesson.id);
            allLessons.add(lesson);
          }
        }

        for (var lesson in _savedLessons) {
          if (!uniqueIds.contains(lesson.id)) {
            uniqueIds.add(lesson.id);
            allLessons.add(lesson);
          }
        }

        lessons = allLessons;
        break;
      default:
        lessons = [];
    }

    // Apply search filter if query is provided
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase().trim();
      lessons = lessons.where((lesson) {
        return lesson.title.toLowerCase().contains(query) ||
            lesson.description.toLowerCase().contains(query);
      }).toList();
    }

    // Apply sort if specified
    if (sortBy != null) {
      switch (sortBy) {
        case 'alphabetical':
          lessons.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
          break;
        case 'createdDate':
          lessons.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          break;
        case 'creator':
          lessons.sort((a, b) => a.creatorId.compareTo(b.creatorId));
          break;
      }
    }

    return lessons;
  }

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
  /// Also removes lesson from all classes that contain it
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
        _savedLessons.removeWhere((lesson) => lesson.id == lessonId);
        _savedLessonIds.remove(lessonId);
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

  /// Generate or get existing share code for lesson
  /// Returns existing code if available, otherwise generates new one
  Future<String?> generateOrGetShareCode(String lessonId) async {
    // First, get the latest lesson data
    final lesson = await getLessonById(lessonId);
    
    // If lesson has existing share code, return it
    if (lesson?.shareCode != null && lesson!.shareCode!.isNotEmpty) {
      return lesson.shareCode;
    }
    
    // Otherwise, generate new share code
    return await shareLesson(lessonId);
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

  /// Save lesson by share code (join lesson)
  /// Returns LessonModel if successful, null if error
  Future<LessonModel?> saveLessonByCode(String code, String userId) async {
    final lessonId = await executeWithLoading(
      () => _lessonRepository.getLessonByShareCode(code),
      onError: (error) => _errorMessage = error,
    );

    if (lessonId == null) {
      _errorMessage = 'Mã chia sẻ không hợp lệ hoặc đã hết hạn';
      notifyListeners();
      return null;
    }

    final lesson = await getLessonById(lessonId);

    if (lesson == null) {
      _errorMessage = 'Không tìm thấy bộ thẻ';
      notifyListeners();
      return null;
    }

    // Check if already saved
    if (_savedLessonIds.contains(lessonId)) {
      _errorMessage = 'Bạn đã lưu bộ thẻ này rồi';
      notifyListeners();
      return lesson;
    }

    // Check if user is the creator
    if (lesson.creatorId == userId) {
      _errorMessage = 'Đây là bộ thẻ của bạn';
      notifyListeners();
      return lesson;
    }

    // Add to saved lessons
    _savedLessonIds.add(lessonId);
    _savedLessons.add(lesson);
    _errorMessage = null;
    notifyListeners();

    return lesson;
  }

  /// Fetch saved lessons by IDs
  Future<void> fetchSavedLessons() async {
    if (_savedLessonIds.isEmpty) {
      _savedLessons = [];
      notifyListeners();
      return;
    }

    await executeWithLoadingState(
      () => _lessonRepository.getLessonsByIds(_savedLessonIds),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (lessons) {
        _savedLessons = lessons;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Set saved lesson IDs (for restoring from local storage)
  void setSavedLessonIds(List<String> ids) {
    _savedLessonIds = ids;
    notifyListeners();
  }

  /// Remove lesson from saved
  void removeSavedLesson(String lessonId) {
    _savedLessonIds.remove(lessonId);
    _savedLessons.removeWhere((lesson) => lesson.id == lessonId);
    notifyListeners();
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
    _savedLessons = [];
    // Note: Don't clear _savedLessonIds as it should persist
    _isLoading = false;
    _isLoadingClassLessons = false;
    _errorMessage = null;
    notifyListeners();
  }
}
