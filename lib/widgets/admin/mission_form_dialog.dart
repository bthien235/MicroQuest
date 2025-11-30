import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/mission_model.dart';
import '../../models/class_model.dart';
import '../../models/lesson_model.dart';
import '../../providers/mission_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';

/// Dialog for creating/editing missions
class MissionFormDialog extends StatefulWidget {
  final MissionModel? mission;

  const MissionFormDialog({super.key, this.mission});

  @override
  State<MissionFormDialog> createState() => _MissionFormDialogState();
}

class _MissionFormDialogState extends State<MissionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _lessonIdController;
  late TextEditingController _requirementTypeController;
  late TextEditingController _requirementValueController;
  late TextEditingController _xpRewardController;

  late MissionType _selectedType;
  late MissionScope _selectedScope;
  late bool _streakEligible;
  late bool _isActive;
  bool _isLoading = false;

  // State cho multi-select classes
  List<ClassModel> _selectedClasses = []; // Danh sách classes đã chọn
  bool _isLoadingClasses = false; // Loading state khi fetch classes
  String? _classesErrorMessage; // Error message khi load classes thất bại

  // State cho multi-select lessons
  List<LessonModel> _selectedLessons = []; // Danh sách lessons đã chọn
  bool _isLoadingLessons = false; // Loading state khi fetch lessons
  String? _lessonsErrorMessage; // Error message khi load lessons thất bại

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data or empty
    _titleController = TextEditingController(text: widget.mission?.title ?? '');
    _descriptionController = TextEditingController(text: widget.mission?.description ?? '');
    _lessonIdController = TextEditingController(text: widget.mission?.lessonId ?? '');
    _requirementTypeController = TextEditingController(text: widget.mission?.requirementType ?? '');
    _requirementValueController = TextEditingController(
      text: widget.mission?.requirementValue.toString() ?? '1',
    );
    _xpRewardController = TextEditingController(
      text: widget.mission?.xpReward.toString() ?? '10',
    );

    _selectedType = widget.mission?.type ?? MissionType.oneTime;
    _selectedScope = widget.mission?.scope ?? MissionScope.global;
    _streakEligible = widget.mission?.streakEligible ?? false;
    _isActive = widget.mission?.isActive ?? true;

    // Load classes và lessons khi dialog mở (để sẵn sàng khi user chọn scope)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadClasses();
      await _loadLessons();
      
      // Nếu đang edit mission, pre-select class/lesson đã chọn
      if (_isEditing) {
        _preselectClassOrLesson();
      }
    });
  }

  /// Pre-select classes hoặc lessons khi edit mission
  void _preselectClassOrLesson() {
    final mission = widget.mission;
    if (mission == null) return;

    final classProvider = context.read<ClassProvider>();
    final lessonProvider = context.read<LessonProvider>();

    // Pre-select classes nếu có (từ array)
    if (mission.classIds.isNotEmpty) {
      final selectedClasses = <ClassModel>[];
      for (final classId in mission.classIds) {
        try {
          final classModel = classProvider.classes.firstWhere(
            (c) => c.id == classId,
          );
          selectedClasses.add(classModel);
        } catch (e) {
          // Class không tìm thấy, bỏ qua
        }
      }
      
      if (selectedClasses.isNotEmpty) {
        setState(() {
          _selectedClasses = selectedClasses;
        });
      }
    }

    // Pre-select lessons nếu có (từ array)
    if (mission.lessonIds.isNotEmpty) {
      final selectedLessons = <LessonModel>[];
      for (final lessonId in mission.lessonIds) {
        try {
          final lessonModel = lessonProvider.lessons.firstWhere(
            (l) => l.id == lessonId,
          );
          selectedLessons.add(lessonModel);
        } catch (e) {
          // Lesson không tìm thấy, bỏ qua
        }
      }
      
      if (selectedLessons.isNotEmpty) {
        setState(() {
          _selectedLessons = selectedLessons;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _lessonIdController.dispose();
    _requirementTypeController.dispose();
    _requirementValueController.dispose();
    _xpRewardController.dispose();
    super.dispose();
  }

  /// Load danh sách classes từ ClassProvider
  /// Admin load TẤT CẢ classes trong hệ thống, không chỉ của mình
  Future<void> _loadClasses() async {
    setState(() {
      _isLoadingClasses = true;
      _classesErrorMessage = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.user;

      // Kiểm tra quyền admin
      if (currentUser == null || !currentUser.isAdmin) {
        setState(() {
          _classesErrorMessage = 'Bạn không có quyền truy cập chức năng này';
          _isLoadingClasses = false;
        });
        return;
      }

      final classProvider = context.read<ClassProvider>();
      
      // Admin load TẤT CẢ classes trong hệ thống
      await classProvider.fetchAllClasses();

      setState(() {
        _isLoadingClasses = false;
      });
    } catch (e) {
      setState(() {
        _classesErrorMessage = 'Lỗi khi tải danh sách lớp: ${e.toString()}';
        _isLoadingClasses = false;
      });
    }
  }

  /// Load danh sách lessons từ LessonProvider
  /// Admin load TẤT CẢ lessons trong hệ thống, không chỉ của mình
  Future<void> _loadLessons() async {
    setState(() {
      _isLoadingLessons = true;
      _lessonsErrorMessage = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.user;

      // Kiểm tra quyền admin
      if (currentUser == null || !currentUser.isAdmin) {
        setState(() {
          _lessonsErrorMessage = 'Bạn không có quyền truy cập chức năng này';
          _isLoadingLessons = false;
        });
        return;
      }

      final lessonProvider = context.read<LessonProvider>();
      
      // Admin load TẤT CẢ lessons trong hệ thống
      await lessonProvider.fetchLessons();

      setState(() {
        _isLoadingLessons = false;
      });
    } catch (e) {
      setState(() {
        _lessonsErrorMessage = 'Lỗi khi tải danh sách bài học: ${e.toString()}';
        _isLoadingLessons = false;
      });
    }
  }

  bool get _isEditing => widget.mission != null;

  bool get _requiresClassSelection => _selectedScope == MissionScope.classScope;

  bool get _requiresLessonSelection => _selectedScope == MissionScope.lesson;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: Text(
        _isEditing ? 'Sửa nhiệm vụ' : 'Tạo nhiệm vụ mới',
        style: AppTextStyles.heading2,
      ),
      content: SizedBox(
        width: 600,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Tiêu đề *',
                    hintText: 'Nhập tiêu đề nhiệm vụ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Tiêu đề không được để trống';
                    }
                    if (value.trim().length < 3) {
                      return 'Tiêu đề phải có ít nhất 3 ký tự';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả *',
                    hintText: 'Nhập mô tả nhiệm vụ',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Mô tả không được để trống';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // Type
                DropdownButtonFormField<MissionType>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Loại *',
                    border: OutlineInputBorder(),
                  ),
                  items: MissionType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // Scope
                DropdownButtonFormField<MissionScope>(
                  value: _selectedScope,
                  decoration: const InputDecoration(
                    labelText: 'Phạm vi *',
                    border: OutlineInputBorder(),
                  ),
                  items: MissionScope.values.map((scope) {
                    return DropdownMenuItem(
                      value: scope,
                      child: Text(scope.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedScope = value;
                        // Clear selected classes khi đổi scope
                        if (!_requiresClassSelection) {
                          _selectedClasses.clear();
                        }
                        // Clear selected lessons khi đổi scope
                        if (!_requiresLessonSelection) {
                          _selectedLessons.clear();
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // Multi-select Classes (chỉ hiện khi scope = class)
                if (_requiresClassSelection) _buildClassMultiSelect(),
                if (_requiresClassSelection) const SizedBox(height: AppDimensions.marginMedium),

                // Multi-select Lessons (chỉ hiện khi scope = lesson)
                if (_requiresLessonSelection) _buildLessonMultiSelect(),
                if (_requiresLessonSelection) const SizedBox(height: AppDimensions.marginMedium),

                // Requirement Type
                TextFormField(
                  controller: _requirementTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Loại yêu cầu *',
                    hintText: 'VD: complete_lessons, complete_cards',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Loại yêu cầu không được để trống';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // Requirement Value
                TextFormField(
                  controller: _requirementValueController,
                  decoration: const InputDecoration(
                    labelText: 'Giá trị yêu cầu *',
                    hintText: 'Số lượng cần hoàn thành',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Giá trị yêu cầu không được để trống';
                    }
                    final intValue = int.tryParse(value);
                    if (intValue == null || intValue <= 0) {
                      return 'Giá trị yêu cầu phải lớn hơn 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // XP Reward
                TextFormField(
                  controller: _xpRewardController,
                  decoration: const InputDecoration(
                    labelText: 'XP thưởng *',
                    hintText: 'Số XP nhận được',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'XP thưởng không được để trống';
                    }
                    final intValue = int.tryParse(value);
                    if (intValue == null || intValue < 0) {
                      return 'XP thưởng không thể là số âm';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // Streak Eligible
                SwitchListTile(
                  title: const Text('Tính vào streak'),
                  subtitle: const Text('Nhiệm vụ này có tính vào chuỗi ngày học không?'),
                  value: _streakEligible,
                  onChanged: (value) {
                    setState(() {
                      _streakEligible = value;
                    });
                  },
                  activeColor: AppColors.primary,
                ),

                // Is Active
                SwitchListTile(
                  title: const Text('Trạng thái hoạt động'),
                  subtitle: const Text('Nhiệm vụ có đang hoạt động không?'),
                  value: _isActive,
                  onChanged: (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                  activeColor: AppColors.success,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_isEditing ? 'Cập nhật' : 'Tạo'),
        ),
      ],
    );
  }

  /// Build UI multi-select lessons
  /// Hiển thị danh sách lessons với checkbox để chọn nhiều
  Widget _buildLessonMultiSelect() {
    final lessonProvider = context.watch<LessonProvider>();
    
    // Admin lấy TẤT CẢ lessons trong hệ thống
    final allLessons = lessonProvider.lessons;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Chọn bài học *',
                  style: AppTextStyles.label,
                ),
                const Spacer(),
                if (_selectedLessons.isNotEmpty)
                  Text(
                    '${_selectedLessons.length} đã chọn',
                    style: AppTextStyles.body3.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),

          // Loading state
          if (_isLoadingLessons)
            const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingLarge),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),

          // Error state
          if (_lessonsErrorMessage != null)
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              child: Column(
                children: [
                  Text(
                    _lessonsErrorMessage!,
                    style: AppTextStyles.body2.copyWith(color: AppColors.error),
                  ),
                  const SizedBox(height: AppDimensions.marginSmall),
                  TextButton.icon(
                    onPressed: _loadLessons,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            ),

          // Lessons list
          if (!_isLoadingLessons && _lessonsErrorMessage == null)
            allLessons.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(AppDimensions.paddingLarge),
                    child: Center(
                      child: Text(
                        'Không có bài học nào',
                        style: AppTextStyles.body2,
                      ),
                    ),
                  )
                : Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: allLessons.length,
                      itemBuilder: (context, index) {
                        final lessonModel = allLessons[index];
                        final isSelected = _selectedLessons.any((l) => l.id == lessonModel.id);

                        return CheckboxListTile(
                          title: Text(
                            lessonModel.title, // Hiển thị TÊN lesson, không phải ID
                            style: AppTextStyles.body1,
                          ),
                          subtitle: Text(
                            '${lessonModel.totalCards} thẻ • ${lessonModel.studyCount} lượt học',
                            style: AppTextStyles.body3.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          value: isSelected,
                          activeColor: AppColors.primary,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                // Thêm lesson vào danh sách đã chọn
                                if (!_selectedLessons.any((l) => l.id == lessonModel.id)) {
                                  _selectedLessons.add(lessonModel);
                                }
                              } else {
                                // Xóa lesson khỏi danh sách đã chọn
                                _selectedLessons.removeWhere((l) => l.id == lessonModel.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),

          // Validation error message
          if (_requiresLessonSelection && _selectedLessons.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              child: Text(
                'Vui lòng chọn ít nhất một bài học',
                style: AppTextStyles.body3.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }

  /// Build UI multi-select classes
  /// Hiển thị danh sách classes với checkbox để chọn nhiều
  Widget _buildClassMultiSelect() {
    final classProvider = context.watch<ClassProvider>();
    
    // Admin lấy TẤT CẢ classes trong hệ thống
    final allClasses = classProvider.classes;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Chọn lớp học *',
                  style: AppTextStyles.label,
                ),
                const Spacer(),
                if (_selectedClasses.isNotEmpty)
                  Text(
                    '${_selectedClasses.length} đã chọn',
                    style: AppTextStyles.body3.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),

          // Loading state
          if (_isLoadingClasses)
            const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingLarge),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),

          // Error state
          if (_classesErrorMessage != null)
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              child: Column(
                children: [
                  Text(
                    _classesErrorMessage!,
                    style: AppTextStyles.body2.copyWith(color: AppColors.error),
                  ),
                  const SizedBox(height: AppDimensions.marginSmall),
                  TextButton.icon(
                    onPressed: _loadClasses,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            ),

          // Classes list
          if (!_isLoadingClasses && _classesErrorMessage == null)
            allClasses.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(AppDimensions.paddingLarge),
                    child: Center(
                      child: Text(
                        'Không có lớp học nào',
                        style: AppTextStyles.body2,
                      ),
                    ),
                  )
                : Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: allClasses.length,
                      itemBuilder: (context, index) {
                        final classModel = allClasses[index];
                        final isSelected = _selectedClasses.any((c) => c.id == classModel.id);

                        return CheckboxListTile(
                          title: Text(
                            classModel.name, // Hiển thị TÊN class, không phải ID
                            style: AppTextStyles.body1,
                          ),
                          subtitle: Text(
                            '${classModel.memberCount} thành viên • ${classModel.lessonCount} bài học',
                            style: AppTextStyles.body3.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          value: isSelected,
                          activeColor: AppColors.primary,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                // Thêm class vào danh sách đã chọn
                                if (!_selectedClasses.any((c) => c.id == classModel.id)) {
                                  _selectedClasses.add(classModel);
                                }
                              } else {
                                // Xóa class khỏi danh sách đã chọn
                                _selectedClasses.removeWhere((c) => c.id == classModel.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),

          // Validation error message
          if (_requiresClassSelection && _selectedClasses.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              child: Text(
                'Vui lòng chọn ít nhất một lớp',
                style: AppTextStyles.body3.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate class selection khi scope = class
    if (_requiresClassSelection && _selectedClasses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất một lớp'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Validate lesson selection khi scope = lesson
    if (_requiresLessonSelection && _selectedLessons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất một bài học'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final missionProvider = context.read<MissionProvider>();
    bool success = false;

    // Lấy classIds và lessonIds từ selected items
    final classIds = _selectedClasses.map((c) => c.id).toList();
    final lessonIds = _selectedLessons.map((l) => l.id).toList();

    // Tạo hoặc update mission với arrays
    if (_isEditing) {
      // Update mission: lấy từ selection hiện tại (cho phép thay đổi)
      success = await missionProvider.updateMission(
        missionId: widget.mission!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        scope: _selectedScope,
        classIds: _requiresClassSelection ? classIds : [],
        lessonIds: _requiresLessonSelection ? lessonIds : [],
        requirementType: _requirementTypeController.text.trim(),
        requirementValue: int.parse(_requirementValueController.text),
        xpReward: int.parse(_xpRewardController.text),
        streakEligible: _streakEligible,
        isActive: _isActive,
      );
    } else {
      // Tạo mission mới với arrays
      success = await missionProvider.createMission(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        scope: _selectedScope,
        classIds: _requiresClassSelection ? classIds : [],
        lessonIds: _requiresLessonSelection ? lessonIds : [],
        requirementType: _requirementTypeController.text.trim(),
        requirementValue: int.parse(_requirementValueController.text),
        xpReward: int.parse(_xpRewardController.text),
        streakEligible: _streakEligible,
        isActive: _isActive,
      );
    }

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      
      // Thông báo thành công
      String message;
      if (_isEditing) {
        message = 'Đã cập nhật nhiệm vụ thành công';
      } else if (_requiresClassSelection && _selectedClasses.isNotEmpty) {
        message = 'Đã tạo nhiệm vụ cho ${_selectedClasses.length} lớp thành công';
      } else if (_requiresLessonSelection && _selectedLessons.isNotEmpty) {
        message = 'Đã tạo nhiệm vụ cho ${_selectedLessons.length} bài học thành công';
      } else {
        message = 'Đã tạo nhiệm vụ thành công';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${missionProvider.errorMessage}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
