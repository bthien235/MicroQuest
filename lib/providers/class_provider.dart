import '../repositories/class_repository.dart';
import '../repositories/lesson_repository.dart';
import '../models/class_model.dart';
import '../models/lesson_model.dart';
import 'base/base_provider.dart';
import 'base/provider_state.dart';

/// Provider for class state management
/// Extends BaseProvider for consistent state handling
class ClassProvider extends BaseProvider {
  final ClassRepository _classRepository;
  final LessonRepository _lessonRepository;

  List<ClassModel> _classes = [];
  List<ClassModel> _teacherClasses = [];
  List<ClassModel> _memberClasses = [];
  List<ClassModel> _searchResults = [];

  bool _isLoading = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  String? _errorMessage;

  // New state for class details
  ProviderState<ClassModel> _classDetailsState = ProviderState.idle();

  // Getters
  List<ClassModel> get classes => _classes;
  List<ClassModel> get teacherClasses => _teacherClasses;
  List<ClassModel> get memberClasses => _memberClasses;
  List<ClassModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  String? get errorMessage => _errorMessage;
  ProviderState<ClassModel> get classDetailsState => _classDetailsState;

  /// Get filtered classes based on filter type and userId
  /// Handles deduplication automatically
  List<ClassModel> getFilteredClasses(
    String filter,
    String? userId, {
    String? searchQuery,
    String? sortBy,
  }) {
    List<ClassModel> classes;

    switch (filter) {
      case 'mine':
        // Only classes created by user (teacher)
        classes = _teacherClasses;
        break;
      case 'saved':
        // Only classes joined (member but not teacher)
        classes = _memberClasses.where((c) => c.teacherId != userId).toList();
        break;
      case 'all':
        // All classes (both created and joined)
        final Set<String> uniqueIds = {};
        final List<ClassModel> allClasses = [];

        for (var classModel in _teacherClasses) {
          if (!uniqueIds.contains(classModel.id)) {
            uniqueIds.add(classModel.id);
            allClasses.add(classModel);
          }
        }

        for (var classModel in _memberClasses) {
          if (!uniqueIds.contains(classModel.id)) {
            uniqueIds.add(classModel.id);
            allClasses.add(classModel);
          }
        }

        classes = allClasses;
        break;
      default:
        classes = [];
    }

    // Apply search filter if query is provided
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase().trim();
      classes = classes.where((classModel) {
        return classModel.name.toLowerCase().contains(query) ||
            classModel.description.toLowerCase().contains(query);
      }).toList();
    }

    // Apply sort if specified
    if (sortBy != null) {
      switch (sortBy) {
        case 'alphabetical':
          classes.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
          break;
        case 'createdDate':
          classes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          break;
        case 'creator':
          classes.sort((a, b) => a.teacherId.compareTo(b.teacherId));
          break;
      }
    }

    return classes;
  }

  // Constructor
  ClassProvider(this._classRepository, this._lessonRepository);

  /// Fetch class details by ID
  /// Returns updated ClassModel with latest data
  Future<void> fetchClassDetails(String classId) async {
    _classDetailsState = ProviderState.loading();
    notifyListeners();

    try {
      final classModel = await _classRepository.getClassById(classId);
      if (classModel != null) {
        _classDetailsState = ProviderState.success(classModel);
      } else {
        _classDetailsState = ProviderState.error('Không tìm thấy lớp học');
      }
    } catch (e) {
      _classDetailsState = ProviderState.error(e.toString());
    }
    notifyListeners();
  }

  /// Fetch all classes (Admin only)
  /// Load tất cả classes trong hệ thống
  Future<void> fetchAllClasses() async {
    await executeWithLoadingState(
      () => _classRepository.getAllClasses(),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (classes) {
        _classes = classes;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Fetch classes by teacher
  Future<void> fetchClassesByTeacher(String teacherId) async {
    await executeWithLoadingState(
      () => _classRepository.getClassesByTeacher(teacherId),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (classes) {
        _teacherClasses = classes;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Fetch classes where user is a member
  Future<void> fetchClassesByMember(String memberId) async {
    await executeWithLoadingState(
      () => _classRepository.getClassesByMember(memberId),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (classes) {
        _memberClasses = classes;
        _errorMessage = null;
      },
      onError: (error) => _errorMessage = error,
    );
  }

  /// Get class by ID
  Future<ClassModel?> getClassById(String classId) async {
    return await executeWithLoading<ClassModel?>(
      () => _classRepository.getClassById(classId),
      onError: (error) {
        _errorMessage = error;
        notifyListeners();
      },
    );
  }

  /// Create new class
  Future<bool> createClass({
    required String name,
    required String description,
    required String teacherId,
    required String teacherName,
  }) async {
    final result = await executeWithLoadingState(
      () => _classRepository.createClass(
        name: name,
        description: description,
        teacherId: teacherId,
        teacherName: teacherName,
      ),
      onStart: () => _isCreating = true,
      onComplete: () => _isCreating = false,
      onSuccess: (_) => _errorMessage = null,
      onError: (error) => _errorMessage = error,
    );

    if (result != null) {
      await fetchClassesByTeacher(teacherId);
      return true;
    }
    return false;
  }

  /// Update class
  Future<bool> updateClass({
    required String classId,
    required String name,
    required String description,
  }) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _classRepository.updateClass(
        classId: classId,
        name: name,
        description: description,
      ),
      onStart: () => _isUpdating = true,
      onComplete: () => _isUpdating = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Delete class
  Future<bool> deleteClass(String classId) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _classRepository.deleteClass(classId),
      onStart: () => _isLoading = true,
      onComplete: () => _isLoading = false,
      onSuccess: (_) {
        _classes.removeWhere((c) => c.id == classId);
        _teacherClasses.removeWhere((c) => c.id == classId);
        _memberClasses.removeWhere((c) => c.id == classId);
        _searchResults.removeWhere((c) => c.id == classId);
        _errorMessage = null;
        success = true;
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Add lesson to class
  Future<bool> addLessonToClass(String classId, String lessonId) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _classRepository.addLessonToClass(classId, lessonId),
      onStart: () => _isUpdating = true,
      onComplete: () => _isUpdating = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
        // Update local state
        _updateClassLessonIds(classId, lessonId, add: true);
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Remove lesson from class
  Future<bool> removeLessonFromClass(String classId, String lessonId) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _classRepository.removeLessonFromClass(classId, lessonId),
      onStart: () => _isUpdating = true,
      onComplete: () => _isUpdating = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
        // Update local state
        _updateClassLessonIds(classId, lessonId, add: false);
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Add member to class (Admin)
  Future<bool> addMemberToClass(String classId, String memberId) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _classRepository.addMemberToClass(classId, memberId),
      onStart: () => _isUpdating = true,
      onComplete: () => _isUpdating = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
        // Update local state
        _updateClassMemberIds(classId, memberId, add: true);
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Helper method to update memberIds in local class lists
  void _updateClassMemberIds(String classId, String memberId, {required bool add}) {
    void updateList(List<ClassModel> list) {
      final index = list.indexWhere((c) => c.id == classId);
      if (index != -1) {
        final classModel = list[index];
        final updatedMemberIds = List<String>.from(classModel.memberIds);
        if (add && !updatedMemberIds.contains(memberId)) {
          updatedMemberIds.add(memberId);
        } else if (!add) {
          updatedMemberIds.remove(memberId);
        }
        list[index] = classModel.copyWith(memberIds: updatedMemberIds);
      }
    }

    updateList(_teacherClasses);
    updateList(_memberClasses);
    updateList(_classes);
    notifyListeners();
  }

  /// Share class - get existing shareCode or generate new one
  /// Returns shareCode or null if error
  /// Set [forceNew] to true to always generate a new code
  Future<String?> shareClass(String classId, {bool forceNew = false}) async {
    try {
      // If forceNew is true, always generate new code
      if (forceNew) {
        final newCode = await _classRepository.generateShareCode(classId);
        return newCode;
      }

      // Fetch latest class data
      final classModel = await _classRepository.getClassById(classId);

      if (classModel == null) {
        _errorMessage = 'Không tìm thấy lớp học';
        notifyListeners();
        return null;
      }

      // If shareCode exists, return it
      if (classModel.shareCode != null && classModel.shareCode!.isNotEmpty) {
        return classModel.shareCode;
      }

      // Generate new shareCode
      final newCode = await _classRepository.generateShareCode(classId);
      return newCode;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Get available lessons to add to class
  /// Filters out lessons already in class
  Future<List<LessonModel>> getAvailableLessonsToAdd(
    String classId,
    String userId,
  ) async {
    try {
      // Fetch class to get current lessonIds
      final classModel = await _classRepository.getClassById(classId);

      if (classModel == null) {
        _errorMessage = 'Không tìm thấy lớp học';
        notifyListeners();
        return [];
      }

      // Fetch user's lessons
      final userLessons = await _lessonRepository.getLessonsByCreator(userId);

      // Filter out lessons already in class
      final availableLessons = userLessons.where((lesson) {
        return !classModel.lessonIds.contains(lesson.id);
      }).toList();

      return availableLessons;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Add multiple lessons to class
  /// Returns number of successfully added lessons
  Future<int> addMultipleLessonsToClass(
    String classId,
    List<String> lessonIds,
  ) async {
    int successCount = 0;

    for (final lessonId in lessonIds) {
      try {
        await _classRepository.addLessonToClass(classId, lessonId);
        successCount++;
        // Update local state for each successful addition
        _updateClassLessonIds(classId, lessonId, add: true);
      } catch (e) {
        // Continue adding other lessons even if one fails
        _errorMessage = e.toString();
      }
    }

    notifyListeners();
    return successCount;
  }

  /// Helper method to update lessonIds in local class lists
  void _updateClassLessonIds(String classId, String lessonId, {required bool add}) {
    // Update in teacherClasses
    final teacherIndex = _teacherClasses.indexWhere((c) => c.id == classId);
    if (teacherIndex != -1) {
      final classModel = _teacherClasses[teacherIndex];
      final updatedLessonIds = List<String>.from(classModel.lessonIds);
      if (add && !updatedLessonIds.contains(lessonId)) {
        updatedLessonIds.add(lessonId);
      } else if (!add) {
        updatedLessonIds.remove(lessonId);
      }
      _teacherClasses[teacherIndex] = classModel.copyWith(lessonIds: updatedLessonIds);
    }

    // Update in memberClasses
    final memberIndex = _memberClasses.indexWhere((c) => c.id == classId);
    if (memberIndex != -1) {
      final classModel = _memberClasses[memberIndex];
      final updatedLessonIds = List<String>.from(classModel.lessonIds);
      if (add && !updatedLessonIds.contains(lessonId)) {
        updatedLessonIds.add(lessonId);
      } else if (!add) {
        updatedLessonIds.remove(lessonId);
      }
      _memberClasses[memberIndex] = classModel.copyWith(lessonIds: updatedLessonIds);
    }

    // Update in classes
    final classIndex = _classes.indexWhere((c) => c.id == classId);
    if (classIndex != -1) {
      final classModel = _classes[classIndex];
      final updatedLessonIds = List<String>.from(classModel.lessonIds);
      if (add && !updatedLessonIds.contains(lessonId)) {
        updatedLessonIds.add(lessonId);
      } else if (!add) {
        updatedLessonIds.remove(lessonId);
      }
      _classes[classIndex] = classModel.copyWith(lessonIds: updatedLessonIds);
    }

    notifyListeners();
  }

  /// Get class by share code
  Future<String?> getClassByShareCode(String code) async {
    return await executeWithLoading<String?>(
      () => _classRepository.getClassByShareCode(code),
      onError: (error) {
        _errorMessage = error;
        notifyListeners();
      },
    );
  }

  /// Join class by share code
  /// Returns ClassModel if successful, null if error
  /// NOTE: Does NOT auto-fetch member classes - caller should refresh manually
  Future<ClassModel?> joinClassByCode(String code, String userId) async {
    try {
      // Get class ID from share code
      final classId = await _classRepository.getClassByShareCode(code);

      if (classId == null) {
        _errorMessage = 'Mã chia sẻ không hợp lệ hoặc đã hết hạn';
        notifyListeners();
        return null;
      }

      // Get class details
      final classModel = await _classRepository.getClassById(classId);

      if (classModel == null) {
        _errorMessage = 'Không tìm thấy lớp học';
        notifyListeners();
        return null;
      }

      // Check if user is already a member
      if (classModel.memberIds.contains(userId)) {
        _errorMessage = 'Bạn đã là thành viên của lớp này';
        notifyListeners();
        return classModel;
      }

      // Add user as member
      await _classRepository.addMemberToClass(classId, userId);

      // NOTE: Không tự động fetch lại để tránh duplicate fetch
      // Caller sẽ tự refresh sau khi nhận được kết quả thành công

      _errorMessage = null;
      notifyListeners();
      return classModel;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Remove member from class (for leaving class)
  Future<bool> removeMemberFromClass(String classId, String memberId) async {
    bool success = false;
    await executeWithLoadingState<void>(
      () => _classRepository.removeMemberFromClass(classId, memberId),
      onStart: () => _isUpdating = true,
      onComplete: () => _isUpdating = false,
      onSuccess: (_) {
        _errorMessage = null;
        success = true;
        // Remove class from local memberClasses list
        _memberClasses.removeWhere((c) => c.id == classId);
      },
      onError: (error) => _errorMessage = error,
    );

    return success;
  }

  /// Remove lesson from all classes that contain it
  /// Used when deleting a lesson
  Future<void> removeLessonFromAllClasses(String lessonId) async {
    try {
      await _classRepository.removeLessonFromAllClasses(lessonId);
      
      // Update local state - remove lessonId from all classes
      _updateAllClassesRemoveLesson(lessonId);
      
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Helper method to remove lessonId from all local class lists
  void _updateAllClassesRemoveLesson(String lessonId) {
    // Update teacherClasses
    for (int i = 0; i < _teacherClasses.length; i++) {
      final classModel = _teacherClasses[i];
      if (classModel.lessonIds.contains(lessonId)) {
        final updatedLessonIds = List<String>.from(classModel.lessonIds)
          ..remove(lessonId);
        _teacherClasses[i] = classModel.copyWith(lessonIds: updatedLessonIds);
      }
    }

    // Update memberClasses
    for (int i = 0; i < _memberClasses.length; i++) {
      final classModel = _memberClasses[i];
      if (classModel.lessonIds.contains(lessonId)) {
        final updatedLessonIds = List<String>.from(classModel.lessonIds)
          ..remove(lessonId);
        _memberClasses[i] = classModel.copyWith(lessonIds: updatedLessonIds);
      }
    }

    // Update classes
    for (int i = 0; i < _classes.length; i++) {
      final classModel = _classes[i];
      if (classModel.lessonIds.contains(lessonId)) {
        final updatedLessonIds = List<String>.from(classModel.lessonIds)
          ..remove(lessonId);
        _classes[i] = classModel.copyWith(lessonIds: updatedLessonIds);
      }
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void clearState() {
    _classes = [];
    _teacherClasses = [];
    _memberClasses = [];
    _searchResults = [];
    _isLoading = false;
    _isCreating = false;
    _isUpdating = false;
    _errorMessage = null;
    notifyListeners();
  }
}
