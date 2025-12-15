import '../api/class_api.dart';
import '../api/code_generator_api.dart';
import '../models/class_model.dart';
import 'mappers/class_mapper.dart';
import 'validators/class_validator.dart';
import '../core/errors/error_handler.dart';

/// Repository for class operations
/// Contains business logic and validation
/// No Firebase imports - uses DTOs from API layer
class ClassRepository {
  final ClassApi _classApi;
  final CodeGeneratorApi _codeGeneratorApi;

  ClassRepository(this._classApi, {CodeGeneratorApi? codeGeneratorApi})
      : _codeGeneratorApi = codeGeneratorApi ?? CodeGeneratorApi();

  /// Get all classes
  Future<List<ClassModel>> getAllClasses() async {
    try {
      final classListDto = await _classApi.getAllClasses();
      return classListDto.classes
          .map((dto) => ClassMapper.fromDto(dto))
          .toList();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get class by ID
  Future<ClassModel?> getClassById(String classId) async {
    try {
      ClassValidator.validateClassId(classId);

      final classDto = await _classApi.getClassById(classId);

      // Check if class exists
      if (classDto.id.isEmpty) {
        return null;
      }

      return ClassMapper.fromDto(classDto);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get classes by teacher
  Future<List<ClassModel>> getClassesByTeacher(String teacherId) async {
    try {
      ClassValidator.validateTeacherId(teacherId);

      final classListDto = await _classApi.getClassesByTeacher(teacherId);
      return classListDto.classes
          .map((dto) => ClassMapper.fromDto(dto))
          .toList();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get classes where user is a member
  Future<List<ClassModel>> getClassesByMember(String memberId) async {
    try {
      ClassValidator.validateMemberId(memberId);

      final classListDto = await _classApi.getClassesByMember(memberId);
      return classListDto.classes
          .map((dto) => ClassMapper.fromDto(dto))
          .toList();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get active classes
  Future<List<ClassModel>> getActiveClasses() async {
    try {
      final classListDto = await _classApi.getActiveClasses();
      return classListDto.classes
          .map((dto) => ClassMapper.fromDto(dto))
          .toList();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Create new class
  Future<String> createClass({
    required String name,
    required String description,
    required String teacherId,
    required String teacherName,
  }) async {
    try {
      // Validate input
      ClassValidator.validateCreateClass(
        name: name,
        description: description,
        teacherId: teacherId,
        teacherName: teacherName,
      );

      final classData = {
        'name': name,
        'description': description,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'memberIds': [teacherId], // Teacher is automatically a member
        'lessonIds': [],
        'isActive': true,
      };

      return await _classApi.createClass(classData);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Update class
  Future<void> updateClass({
    required String classId,
    required String name,
    required String description,
  }) async {
    try {
      // Validate input
      ClassValidator.validateUpdateClass(
        classId: classId,
        name: name,
        description: description,
      );

      final classData = {'name': name, 'description': description};

      await _classApi.updateClass(classId, classData);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Delete class
  Future<void> deleteClass(String classId) async {
    try {
      ClassValidator.validateClassId(classId);
      await _classApi.deleteClass(classId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Add member to class
  Future<void> addMemberToClass(String classId, String memberId) async {
    try {
      ClassValidator.validateClassId(classId);
      ClassValidator.validateMemberId(memberId);

      await _classApi.addMemberToClass(classId, memberId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Remove member from class
  Future<void> removeMemberFromClass(String classId, String memberId) async {
    try {
      ClassValidator.validateClassId(classId);
      ClassValidator.validateMemberId(memberId);

      await _classApi.removeMemberFromClass(classId, memberId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Add lesson to class
  Future<void> addLessonToClass(String classId, String lessonId) async {
    try {
      ClassValidator.validateClassId(classId);
      ClassValidator.validateLessonId(lessonId);

      await _classApi.addLessonToClass(classId, lessonId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Remove lesson from class
  Future<void> removeLessonFromClass(String classId, String lessonId) async {
    try {
      ClassValidator.validateClassId(classId);
      ClassValidator.validateLessonId(lessonId);

      await _classApi.removeLessonFromClass(classId, lessonId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Update class status (activate/deactivate)
  Future<void> updateClassStatus(String classId, bool isActive) async {
    try {
      ClassValidator.validateClassId(classId);
      await _classApi.updateClassStatus(classId, isActive);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Search classes
  Future<List<ClassModel>> searchClasses(String searchTerm) async {
    try {
      if (searchTerm.isEmpty) {
        return [];
      }

      final classListDto = await _classApi.searchClasses(searchTerm);
      return classListDto.classes
          .map((dto) => ClassMapper.fromDto(dto))
          .toList();
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Generate share code for class
  /// Sử dụng CodeGeneratorApi để đảm bảo mã unique trên toàn hệ thống
  Future<String> generateShareCode(String classId) async {
    try {
      ClassValidator.validateClassId(classId);
      
      // Sinh mã unique trên toàn hệ thống
      final uniqueCode = await _codeGeneratorApi.generateUniqueCode();
      
      // Lưu mã vào class
      return await _classApi.generateShareCode(classId, uniqueCode: uniqueCode);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Get class by share code
  Future<String?> getClassByShareCode(String code) async {
    try {
      return await _classApi.getClassByShareCode(code);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }

  /// Remove lesson from all classes that contain it
  Future<void> removeLessonFromAllClasses(String lessonId) async {
    try {
      ClassValidator.validateLessonId(lessonId);
      await _classApi.removeLessonFromAllClasses(lessonId);
    } catch (e) {
      throw Exception(ErrorHandler.handleFirestoreError(e));
    }
  }
}
