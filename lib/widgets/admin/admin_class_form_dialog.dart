import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ai_suggestion_provider.dart';
import '../../models/class_model.dart';
import '../../models/lesson_model.dart';
import '../../models/user_model.dart';
import '../../models/ai_suggestion_result_model.dart';
import '../../models/card_model.dart';
import '../../models/suggested_lesson_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/config/app_config.dart';
import '../../widgets/common/ai_buttons_widget.dart';
import '../../widgets/ai_suggestion/ai_suggestion_dialog.dart';
import '../../widgets/dialogs/api_key_not_configured_dialog.dart';
import 'user_selection_dialog.dart';

/// Dialog for creating/editing classes by admin
/// Includes user selection for teacher/members and lesson selection
class AdminClassFormDialog extends StatefulWidget {
  final ClassModel? classModel;

  const AdminClassFormDialog({super.key, this.classModel});

  @override
  State<AdminClassFormDialog> createState() => _AdminClassFormDialogState();
}

class _AdminClassFormDialogState extends State<AdminClassFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  String? _selectedTeacherId;
  List<String> _selectedMemberIds = [];
  List<String> _selectedLessonIds = [];
  List<SuggestedLesson> _newLessonsToCreate = [];
  bool _isLoading = false;

  bool get isEditing => widget.classModel != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.classModel?.name ?? '');
    _descriptionController = TextEditingController(text: widget.classModel?.description ?? '');
    _selectedTeacherId = widget.classModel?.teacherId;
    _selectedMemberIds = List.from(widget.classModel?.memberIds ?? []);
    _selectedLessonIds = List.from(widget.classModel?.lessonIds ?? []);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      final lessonProvider = context.read<LessonProvider>();
      if (userProvider.allUsers.isEmpty) userProvider.getAllUsers();
      if (lessonProvider.lessons.isEmpty) lessonProvider.fetchLessons();

      if (!isEditing && _selectedTeacherId == null) {
        final authProvider = context.read<AuthProvider>();
        setState(() {
          _selectedTeacherId = authProvider.user?.uid;
          if (_selectedTeacherId != null) _selectedMemberIds = [_selectedTeacherId!];
        });
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTeacherId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn giáo viên'), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isLoading = true);

    final classProvider = context.read<ClassProvider>();
    final userProvider = context.read<UserProvider>();

    String teacherName = '';
    try {
      final teacher = userProvider.allUsers.firstWhere((u) => u.uid == _selectedTeacherId);
      teacherName = teacher.displayName;
    } catch (e) {
      teacherName = 'Unknown';
    }

    bool success;
    if (isEditing) {
      success = await classProvider.updateClass(
        classId: widget.classModel!.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
      );

      if (success) {
        // Update members
        final currentMembers = widget.classModel!.memberIds;
        final newMembers = _selectedMemberIds.where((id) => !currentMembers.contains(id)).toList();
        final removedMembers = currentMembers.where((id) => !_selectedMemberIds.contains(id) && id != _selectedTeacherId).toList();

        for (final memberId in newMembers) {
          await classProvider.addMemberToClass(widget.classModel!.id, memberId);
        }
        for (final memberId in removedMembers) {
          await classProvider.removeMemberFromClass(widget.classModel!.id, memberId);
        }

        // Update lessons
        final currentLessons = widget.classModel!.lessonIds;
        final newLessons = _selectedLessonIds.where((id) => !currentLessons.contains(id)).toList();
        final removedLessons = currentLessons.where((id) => !_selectedLessonIds.contains(id)).toList();

        for (final lessonId in newLessons) {
          await classProvider.addLessonToClass(widget.classModel!.id, lessonId);
        }
        for (final lessonId in removedLessons) {
          await classProvider.removeLessonFromClass(widget.classModel!.id, lessonId);
        }
      }
    } else {
      if (!_selectedMemberIds.contains(_selectedTeacherId)) {
        _selectedMemberIds.insert(0, _selectedTeacherId!);
      }

      success = await classProvider.createClass(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        teacherId: _selectedTeacherId!,
        teacherName: teacherName,
      );

      if (success) {
        await classProvider.fetchClassesByTeacher(_selectedTeacherId!);
        final newClass = classProvider.teacherClasses.lastOrNull;
        if (newClass != null) {
          // Add members
          for (final memberId in _selectedMemberIds) {
            if (memberId != _selectedTeacherId) {
              await classProvider.addMemberToClass(newClass.id, memberId);
            }
          }
          // Add existing lessons
          for (final lessonId in _selectedLessonIds) {
            await classProvider.addLessonToClass(newClass.id, lessonId);
          }
          // Create new lessons from AI suggestion
          if (_newLessonsToCreate.isNotEmpty) {
            await _createNewLessonsFromAI(classProvider, newClass.id);
          }
        }
      }
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      classProvider.fetchAllClasses();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Đã cập nhật lớp học' : 'Đã tạo lớp học mới'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: ${classProvider.errorMessage}'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _selectMembers() async {
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => UserSelectionDialog(selectedUserIds: _selectedMemberIds, title: 'Chọn thành viên'),
    );

    if (result != null) {
      setState(() {
        _selectedMemberIds = result;
        if (_selectedTeacherId != null && !_selectedMemberIds.contains(_selectedTeacherId)) {
          _selectedMemberIds.insert(0, _selectedTeacherId!);
        }
      });
    }
  }

  // ============ AI Features ============

  Future<void> _handleUploadDocument() async {
    if (!AppConfig.isGeminiConfigured) {
      ApiKeyNotConfiguredDialog.show(context);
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
      ApiKeyNotConfiguredDialog.show(context);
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
      userId: _selectedTeacherId ?? authProvider.user!.uid,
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

    final className = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    if (className.isNotEmpty || description.isNotEmpty) {
      return 'Tên lớp học: $className\nMô tả: $description';
    }

    return null;
  }

  void _applySuggestion(AISuggestionResult suggestion) {
    final lessonProvider = context.read<LessonProvider>();
    final availableLessons = _selectedTeacherId != null
        ? lessonProvider.lessons.where((l) => l.creatorId == _selectedTeacherId).toList()
        : <LessonModel>[];

    setState(() {
      _nameController.text = suggestion.suggestedClassName;
      _descriptionController.text = suggestion.suggestedDescription;
      _newLessonsToCreate.clear();

      for (final suggestedLesson in suggestion.suggestedLessons) {
        if (suggestedLesson.isExisting && suggestedLesson.existingLessonId != null) {
          // Add existing lesson if not already selected
          if (!_selectedLessonIds.contains(suggestedLesson.existingLessonId)) {
            final exists = availableLessons.any((l) => l.id == suggestedLesson.existingLessonId);
            if (exists) {
              _selectedLessonIds.add(suggestedLesson.existingLessonId!);
            }
          }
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

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  Future<void> _createNewLessonsFromAI(ClassProvider classProvider, String classId) async {
    final lessonProvider = context.read<LessonProvider>();

    for (var suggestedLesson in _newLessonsToCreate) {
      final cards = suggestedLesson.cards.asMap().entries.map((entry) => CardModel(
        id: '',
        front: entry.value.front,
        back: entry.value.back,
        order: entry.key,
        difficulty: 'easy',
      )).toList();

      final lessonSuccess = await lessonProvider.createLessonWithCards(
        title: suggestedLesson.title,
        description: suggestedLesson.description,
        creatorId: _selectedTeacherId!,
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
        await classProvider.addLessonToClass(classId, createdLesson.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final lessonProvider = context.watch<LessonProvider>();
    final screenSize = MediaQuery.of(context).size;

    // Filter lessons by selected teacher (creator)
    final availableLessons = _selectedTeacherId != null
        ? lessonProvider.lessons.where((l) => l.creatorId == _selectedTeacherId).toList()
        : <LessonModel>[];

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: screenSize.width * 0.9,
          maxHeight: screenSize.height * 0.85,
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(isEditing ? Icons.edit : Icons.add, color: AppColors.primary),
                const SizedBox(width: AppDimensions.marginSmall),
                Text(isEditing ? 'Sửa lớp học' : 'Tạo lớp học mới', style: AppTextStyles.heading2),
                const Spacer(),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const Divider(),
            // Content
            Expanded(
              child: Form(
                key: _formKey,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Class info + Members
                    Expanded(
                      flex: 2,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _nameController,
                              style: AppTextStyles.body1,
                              decoration: _buildInputDecoration('Tên lớp học', Icons.class_),
                              validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập tên lớp học' : null,
                            ),
                            const SizedBox(height: AppDimensions.marginMedium),
                            TextFormField(
                              controller: _descriptionController,
                              style: AppTextStyles.body1,
                              maxLines: 2,
                              decoration: _buildInputDecoration('Mô tả', Icons.description),
                            ),
                            const SizedBox(height: AppDimensions.marginMedium),
                            // AI Buttons
                            AIButtonsWidget(
                              onUploadDocument: _handleUploadDocument,
                              onAISuggestion: _handleAISuggestion,
                              isLessonMode: false,
                            ),
                            const SizedBox(height: AppDimensions.marginMedium),
                            if (!isEditing) ...[
                              const Text('Giáo viên', style: AppTextStyles.label),
                              const SizedBox(height: AppDimensions.marginSmall),
                              _buildTeacherDropdown(userProvider.allUsers),
                              const SizedBox(height: AppDimensions.marginMedium),
                            ],
                            const Text('Thành viên', style: AppTextStyles.label),
                            const SizedBox(height: AppDimensions.marginSmall),
                            _buildMembersSection(userProvider.allUsers),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.marginMedium),
                    // Right: Lessons
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Bộ thẻ (${_selectedLessonIds.length + _newLessonsToCreate.length})', style: AppTextStyles.label),
                              const Spacer(),
                              if (_newLessonsToCreate.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${_newLessonsToCreate.length} mới từ AI',
                                    style: AppTextStyles.body3.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              if (_selectedTeacherId != null)
                                Text(
                                  'Của: ${_getTeacherName(userProvider.allUsers)}',
                                  style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppDimensions.marginSmall),
                          Expanded(
                            child: _selectedTeacherId == null
                                ? const Center(child: Text('Chọn giáo viên trước', style: AppTextStyles.body2))
                                : availableLessons.isEmpty
                                    ? Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.library_books_outlined, size: 48, color: AppColors.textSecondary),
                                            const SizedBox(height: 8),
                                            Text('Giáo viên chưa có bộ thẻ nào', style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary)),
                                          ],
                                        ),
                                      )
                                    : ListView.builder(
                                        itemCount: availableLessons.length,
                                        itemBuilder: (context, index) {
                                          final lesson = availableLessons[index];
                                          final isSelected = _selectedLessonIds.contains(lesson.id);
                                          return CheckboxListTile(
                                            value: isSelected,
                                            onChanged: (value) {
                                              setState(() {
                                                if (value == true) {
                                                  _selectedLessonIds.add(lesson.id);
                                                } else {
                                                  _selectedLessonIds.remove(lesson.id);
                                                }
                                              });
                                            },
                                            title: Text(lesson.title, style: AppTextStyles.body2),
                                            subtitle: Text('${lesson.totalCards} thẻ', style: AppTextStyles.body3),
                                            secondary: const Icon(Icons.library_books, size: 20),
                                            dense: true,
                                            activeColor: AppColors.primary,
                                          );
                                        },
                                      ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: _isLoading ? null : () => Navigator.pop(context), child: const Text('Hủy')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.textWhite),
                  child: _isLoading
                      ? const SizedBox(width: AppDimensions.iconMedium, height: AppDimensions.iconMedium, child: CircularProgressIndicator(color: AppColors.textWhite, strokeWidth: 2))
                      : Text(isEditing ? 'Cập nhật' : 'Tạo mới'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getTeacherName(List<UserModel> users) {
    try {
      return users.firstWhere((u) => u.uid == _selectedTeacherId).displayName;
    } catch (e) {
      return 'Unknown';
    }
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.inputBackground,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMedium), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMedium), borderSide: const BorderSide(color: AppColors.primary)),
    );
  }

  Widget _buildTeacherDropdown(List<UserModel> users) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
      decoration: BoxDecoration(color: AppColors.inputBackground, borderRadius: BorderRadius.circular(AppDimensions.radiusMedium)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedTeacherId,
          hint: const Text('Chọn giáo viên'),
          isExpanded: true,
          dropdownColor: AppColors.cardBackground,
          style: AppTextStyles.body1,
          items: users.map((user) {
            return DropdownMenuItem<String>(
              value: user.uid,
              child: Text('${user.displayName} (${user.email})', style: AppTextStyles.body2, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedTeacherId = value;
              // Reset lessons when teacher changes
              _selectedLessonIds.clear();
              if (value != null && !_selectedMemberIds.contains(value)) {
                _selectedMemberIds.insert(0, value);
              }
            });
          },
        ),
      ),
    );
  }

  Widget _buildMembersSection(List<UserModel> allUsers) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_selectedMemberIds.length} thành viên', style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary)),
              TextButton.icon(onPressed: _selectMembers, icon: const Icon(Icons.person_add, size: 16), label: const Text('Thêm')),
            ],
          ),
          if (_selectedMemberIds.isNotEmpty)
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: _selectedMemberIds.take(5).map((id) {
                final user = allUsers.firstWhere(
                  (u) => u.uid == id,
                  orElse: () => UserModel(
                    uid: id, email: '', displayName: id, level: 1, xp: 0, streak: 0, longestStreak: 0,
                    createdAt: DateTime.now(), lastActiveDate: DateTime.now(), updatedAt: DateTime.now(), achievements: const {},
                  ),
                );
                final isTeacher = id == _selectedTeacherId;
                return Chip(
                  label: Text('${user.displayName}${isTeacher ? ' (GV)' : ''}', style: AppTextStyles.body3),
                  deleteIcon: isTeacher ? null : const Icon(Icons.close, size: 14),
                  onDeleted: isTeacher ? null : () => setState(() => _selectedMemberIds.remove(id)),
                  backgroundColor: isTeacher ? AppColors.primary.withValues(alpha: 0.1) : AppColors.cardBackground,
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          if (_selectedMemberIds.length > 5)
            Text('+${_selectedMemberIds.length - 5} người khác', style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
