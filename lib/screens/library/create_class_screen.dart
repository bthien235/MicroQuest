import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/ai_suggestion_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/ai_suggestion_result_model.dart';
import 'package:microquest/models/suggested_lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/buttons/primary_button.dart';
import 'package:microquest/widgets/ai_suggestion/ai_suggestion_dialog.dart';
import 'package:microquest/widgets/library/create_class/class_info_section.dart';
import 'package:microquest/widgets/library/create_class/lesson_selection_section.dart';
import 'package:microquest/widgets/library/create_class/ai_buttons_section.dart';
import 'package:microquest/widgets/library/create_class/add_lesson_modal.dart';
import 'package:microquest/core/config/app_config.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

class CreateClassScreen extends StatefulWidget {
  final ClassModel? classToEdit;

  const CreateClassScreen({super.key, this.classToEdit});

  @override
  State<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends State<CreateClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _classNameController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<LessonModel> _selectedLessons = [];
  final List<SuggestedLesson> _newLessonsToCreate = [];

  List<LessonModel> _availableLessons = [];
  bool _isLoadingLessons = false;
  bool _isInitLoading = false;
  bool _isSubmitting = false;

  bool get _isEditing => widget.classToEdit != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAvailableLessons();
      _initEditMode();
    });
  }

  @override
  void dispose() {
    _classNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _isEditing ? 'Chỉnh sửa lớp học' : 'Tạo lớp học mới',
      actions: [_buildSubmitButton()],
      body: _isInitLoading ? const LoadingIndicator() : _buildBody(),
    );
  }

  // ============ UI Builders ============

  Widget _buildSubmitButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: PrimaryButton(
        text: _isEditing ? 'Lưu' : 'Tạo lớp',
        onPressed: _isSubmitting ? null : _handleSubmit,
        isLoading: _isSubmitting,
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClassInfoSection(
              classNameController: _classNameController,
              descriptionController: _descriptionController,
              aiButtonsWidget: AIButtonsSection(
                onUploadDocument: _handleUploadDocument,
                onAISuggestion: _handleAISuggestion,
              ),
            ),
            const SizedBox(height: 24),
            LessonSelectionSection(
              selectedLessons: _selectedLessons,
              newLessonsToCreate: _newLessonsToCreate,
              currentUserId: _getCurrentUserId(),
              onAddLesson: _showAddLessonModal,
              onCreateLesson: _navigateToCreateStudySet,
              onRemoveSelectedLesson: _removeSelectedLesson,
              onRemoveNewLesson: _removeNewLesson,
            ),
          ],
        ),
      ),
    );
  }

  // ============ Data Loading ============

  Future<void> _initEditMode() async {
    if (!_isEditing) return;

    setState(() => _isInitLoading = true);

    _classNameController.text = widget.classToEdit!.name;
    _descriptionController.text = widget.classToEdit!.description;

    if (widget.classToEdit!.lessonIds.isNotEmpty) {
      final lessonProvider = context.read<LessonProvider>();
      await lessonProvider.fetchLessonsByIds(widget.classToEdit!.lessonIds);

      if (mounted) {
        setState(() => _selectedLessons.addAll(lessonProvider.classLessons));
      }
    }

    if (mounted) {
      setState(() => _isInitLoading = false);
    }
  }

  Future<void> _loadAvailableLessons() async {
    setState(() => _isLoadingLessons = true);

    final lessonProvider = context.read<LessonProvider>();
    final authProvider = context.read<AuthProvider>();

    if (authProvider.user != null) {
      await lessonProvider.fetchLessonsByCreator(authProvider.user!.uid);
      if (mounted) {
        setState(() {
          _availableLessons = lessonProvider.userLessons;
          _isLoadingLessons = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoadingLessons = false);
      }
    }
  }

  // ============ Lesson Management ============

  void _showAddLessonModal() {
    AddLessonModal.show(
      context: context,
      availableLessons: _availableLessons,
      selectedLessons: _selectedLessons,
      isLoading: _isLoadingLessons,
      onLessonSelected: (lesson) {
        setState(() => _selectedLessons.add(lesson));
      },
    );
  }

  Future<void> _navigateToCreateStudySet() async {
    final result = await Navigator.pushNamed(context, RouteNames.createStudySet);

    if (result != null && result is LessonModel) {
      setState(() => _selectedLessons.add(result));

      if (mounted) {
        _showSnackBar('Đã thêm bộ thẻ "${result.title}" vào lớp', AppColors.success);
      }

      _loadAvailableLessons();
    }
  }

  void _removeSelectedLesson(int index) {
    setState(() => _selectedLessons.removeAt(index));
  }

  void _removeNewLesson(int index) {
    setState(() => _newLessonsToCreate.removeAt(index));
  }

  // ============ AI Features ============

  Future<void> _handleUploadDocument() async {
    if (!AppConfig.isGeminiConfigured) {
      _showApiKeyNotConfiguredDialog();
      return;
    }

    final aiProvider = context.read<AISuggestionProvider>();
    final success = await aiProvider.pickAndParseDocument();

    if (mounted) {
      if (success) {
        _showSnackBar('Đã tải tài liệu thành công', AppColors.success);
      } else if (aiProvider.suggestionState.isError) {
        _showSnackBar(
          aiProvider.suggestionState.errorMessage ?? 'Không thể đọc tài liệu',
          AppColors.error,
        );
      }
    }
  }

  Future<void> _handleAISuggestion() async {
    if (!AppConfig.isGeminiConfigured) {
      _showApiKeyNotConfiguredDialog();
      return;
    }

    final aiProvider = context.read<AISuggestionProvider>();
    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      _showSnackBar('Vui lòng đăng nhập để sử dụng tính năng này', AppColors.error);
      return;
    }

    final contentToAnalyze = _getContentToAnalyze(aiProvider);

    if (contentToAnalyze == null || contentToAnalyze.isEmpty) {
      _showSnackBar(
        'Vui lòng tải tài liệu hoặc nhập thông tin lớp học trước',
        AppColors.warning,
      );
      return;
    }

    final success = await aiProvider.generateSuggestion(
      userId: authProvider.user!.uid,
      additionalContent: contentToAnalyze,
    );

    if (success && mounted && aiProvider.hasSuggestion) {
      final result = await AISuggestionDialog.show(
        context,
        suggestion: aiProvider.suggestion!,
      );

      if (result != null && mounted) {
        _applySuggestion(result);
      }
    } else if (!success && mounted) {
      _showSnackBar(
        aiProvider.suggestionState.errorMessage ?? 'Không thể tạo gợi ý',
        AppColors.error,
      );
    }
  }

  String? _getContentToAnalyze(AISuggestionProvider aiProvider) {
    if (aiProvider.hasExtractedContent) {
      return aiProvider.extractedContent;
    }

    final className = _classNameController.text.trim();
    final description = _descriptionController.text.trim();

    if (className.isNotEmpty || description.isNotEmpty) {
      return 'Tên lớp học: $className\nMô tả: $description';
    }

    return null;
  }

  void _applySuggestion(AISuggestionResult suggestion) {
    setState(() {
      _classNameController.text = suggestion.suggestedClassName;
      _descriptionController.text = suggestion.suggestedDescription;
      _newLessonsToCreate.clear();

      for (final suggestedLesson in suggestion.suggestedLessons) {
        if (suggestedLesson.isExisting && suggestedLesson.existingLessonId != null) {
          _addExistingLessonFromSuggestion(suggestedLesson);
        } else {
          _newLessonsToCreate.add(suggestedLesson);
        }
      }
    });

    context.read<AISuggestionProvider>().clearSuggestion();

    _showSnackBar(
      'Đã áp dụng gợi ý: ${suggestion.existingLessonCount} lesson có sẵn, ${suggestion.newLessonCount} lesson mới',
      AppColors.success,
    );
  }

  void _addExistingLessonFromSuggestion(SuggestedLesson suggestedLesson) {
    final existingLesson = _availableLessons.firstWhere(
      (l) => l.id == suggestedLesson.existingLessonId,
      orElse: () => LessonModel(
        id: suggestedLesson.existingLessonId!,
        title: suggestedLesson.title,
        description: suggestedLesson.description,
        creatorId: '',
        isPublic: false,
        tags: [],
        totalCards: suggestedLesson.cardCount,
        studyCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    // Avoid duplicates
    if (!_selectedLessons.any((l) => l.id == existingLesson.id)) {
      _selectedLessons.add(existingLesson);
    }
  }

  // ============ Submit Handling ============

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;

    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      _showSnackBar('Vui lòng đăng nhập để tiếp tục', AppColors.error);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (_isEditing) {
        await _updateClass();
      } else {
        await _createClass(authProvider);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Lỗi: ${e.toString()}', AppColors.error);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _updateClass() async {
    final classProvider = context.read<ClassProvider>();

    await classProvider.updateClass(
      classId: widget.classToEdit!.id,
      name: _classNameController.text.trim(),
      description: _descriptionController.text.trim(),
    );

    await _syncLessonChanges(classProvider);

    if (mounted) {
      _showSnackBar('Đã cập nhật lớp học!', AppColors.success);
      Navigator.pop(context, true);
    }
  }

  Future<void> _syncLessonChanges(ClassProvider classProvider) async {
    final currentLessonIds = widget.classToEdit!.lessonIds;
    final newLessonIds = _selectedLessons.map((l) => l.id).toList();

    final toAdd = newLessonIds.where((id) => !currentLessonIds.contains(id)).toList();
    final toRemove = currentLessonIds.where((id) => !newLessonIds.contains(id)).toList();

    for (var id in toAdd) {
      await classProvider.addLessonToClass(widget.classToEdit!.id, id);
    }

    for (var id in toRemove) {
      await classProvider.removeLessonFromClass(widget.classToEdit!.id, id);
    }
  }

  Future<void> _createClass(AuthProvider authProvider) async {
    final classProvider = context.read<ClassProvider>();

    final success = await classProvider.createClass(
      name: _classNameController.text.trim(),
      description: _descriptionController.text.trim(),
      teacherId: authProvider.user!.uid,
      teacherName: authProvider.user!.displayName,
    );

    if (!success) {
      if (mounted) {
        _showSnackBar('Lỗi: ${classProvider.errorMessage}', AppColors.error);
      }
      return;
    }

    final newClass = _findNewestClass(classProvider);
    if (newClass == null) {
      if (mounted) Navigator.pop(context);
      return;
    }

    await _addLessonsToNewClass(classProvider, newClass, authProvider);

    if (mounted) {
      _showSnackBar('Tạo lớp học thành công!', AppColors.success);
      Navigator.of(context).pushReplacementNamed(
        RouteNames.classDetails,
        arguments: newClass,
      );
    }
  }

  ClassModel? _findNewestClass(ClassProvider classProvider) {
    final classes = classProvider.teacherClasses;
    if (classes.isEmpty) return null;

    return classes.reduce(
      (curr, next) => curr.createdAt.isAfter(next.createdAt) ? curr : next,
    );
  }

  Future<void> _addLessonsToNewClass(
    ClassProvider classProvider,
    ClassModel newClass,
    AuthProvider authProvider,
  ) async {
    // Add selected existing lessons
    for (var lesson in _selectedLessons) {
      await classProvider.addLessonToClass(newClass.id, lesson.id);
    }

    // Create new lessons from AI suggestion
    if (_newLessonsToCreate.isNotEmpty) {
      await _createNewLessonsFromAI(classProvider, newClass, authProvider);
    }
  }

  Future<void> _createNewLessonsFromAI(
    ClassProvider classProvider,
    ClassModel newClass,
    AuthProvider authProvider,
  ) async {
    final lessonProvider = context.read<LessonProvider>();

    for (var suggestedLesson in _newLessonsToCreate) {
      final cards = _convertSuggestedCards(suggestedLesson);

      final lessonSuccess = await lessonProvider.createLessonWithCards(
        title: suggestedLesson.title,
        description: suggestedLesson.description,
        creatorId: authProvider.user!.uid,
        isPublic: false,
        tags: [],
        cards: cards,
      );

      if (lessonSuccess) {
        final createdLesson = lessonProvider.userLessons.firstWhere(
          (l) => l.title == suggestedLesson.title,
          orElse: () => lessonProvider.userLessons.reduce(
            (curr, next) => curr.createdAt.isAfter(next.createdAt) ? curr : next,
          ),
        );
        await classProvider.addLessonToClass(newClass.id, createdLesson.id);
      }
    }
  }

  List<CardModel> _convertSuggestedCards(SuggestedLesson suggestedLesson) {
    return suggestedLesson.cards.asMap().entries.map((entry) => CardModel(
      id: '',
      front: entry.value.front,
      back: entry.value.back,
      order: entry.key,
      difficulty: 'easy',
    )).toList();
  }

  // ============ Helpers ============

  String? _getCurrentUserId() {
    return context.read<AuthProvider>().user?.uid;
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  void _showApiKeyNotConfiguredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Chưa cấu hình API', style: AppTextStyles.heading3),
        content: const Text(
          'Tính năng AI cần cấu hình Gemini API key. Vui lòng liên hệ quản trị viên để được hỗ trợ.',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
