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

  List<ClassModel> _selectedClasses = [];
  bool _isLoadingClasses = false;
  String? _classesErrorMessage;

  List<LessonModel> _selectedLessons = [];
  bool _isLoadingLessons = false;
  String? _lessonsErrorMessage;


  @override
  void initState() {
    super.initState();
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

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadClasses();
      await _loadLessons();
      if (_isEditing) {
        _preselectClassOrLesson();
      }
    });
  }

  void _preselectClassOrLesson() {
    final mission = widget.mission;
    if (mission == null) return;

    final classProvider = context.read<ClassProvider>();
    final lessonProvider = context.read<LessonProvider>();

    if (mission.classIds.isNotEmpty) {
      final selectedClasses = <ClassModel>[];
      for (final classId in mission.classIds) {
        try {
          final classModel = classProvider.classes.firstWhere((c) => c.id == classId);
          selectedClasses.add(classModel);
        } catch (e) {
          // Class không tìm thấy
        }
      }
      if (selectedClasses.isNotEmpty) {
        setState(() => _selectedClasses = selectedClasses);
      }
    }

    if (mission.lessonIds.isNotEmpty) {
      final selectedLessons = <LessonModel>[];
      for (final lessonId in mission.lessonIds) {
        try {
          final lessonModel = lessonProvider.lessons.firstWhere((l) => l.id == lessonId);
          selectedLessons.add(lessonModel);
        } catch (e) {
          // Lesson không tìm thấy
        }
      }
      if (selectedLessons.isNotEmpty) {
        setState(() => _selectedLessons = selectedLessons);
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

  Future<void> _loadClasses() async {
    setState(() {
      _isLoadingClasses = true;
      _classesErrorMessage = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.user;

      if (currentUser == null || !currentUser.isAdmin) {
        setState(() {
          _classesErrorMessage = 'Bạn không có quyền truy cập chức năng này';
          _isLoadingClasses = false;
        });
        return;
      }

      final classProvider = context.read<ClassProvider>();
      await classProvider.fetchAllClasses();
      setState(() => _isLoadingClasses = false);
    } catch (e) {
      setState(() {
        _classesErrorMessage = 'Lỗi khi tải danh sách lớp: ${e.toString()}';
        _isLoadingClasses = false;
      });
    }
  }

  Future<void> _loadLessons() async {
    setState(() {
      _isLoadingLessons = true;
      _lessonsErrorMessage = null;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.user;

      if (currentUser == null || !currentUser.isAdmin) {
        setState(() {
          _lessonsErrorMessage = 'Bạn không có quyền truy cập chức năng này';
          _isLoadingLessons = false;
        });
        return;
      }

      final lessonProvider = context.read<LessonProvider>();
      await lessonProvider.fetchLessons();
      setState(() => _isLoadingLessons = false);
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


  // Custom InputDecoration gọn gàng
  InputDecoration _buildInputDecoration({
    required String label,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
      hintText: hint,
      hintStyle: AppTextStyles.body3.copyWith(color: AppColors.textHint),
      filled: true,
      fillColor: AppColors.inputBackground,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      errorStyle: AppTextStyles.body3.copyWith(color: AppColors.error),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: 12,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Container(
        width: 1000,
        height: screenHeight * 0.85,
        child: Column(
          children: [
            // Header - Fixed
            _buildHeader(),
            
            // Content - 2 Columns (No scroll on main container)
            Expanded(
              child: Form(
                key: _formKey,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column - Fixed content
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBasicInfoSection(),
                            const SizedBox(height: AppDimensions.marginLarge),
                            _buildScopeSection(),
                            const SizedBox(height: AppDimensions.marginLarge),
                            _buildSettingsSection(),
                          ],
                        ),
                      ),
                    ),
                    
                    // Divider
                    Container(
                      width: 1,
                      color: AppColors.borderLight,
                    ),
                    
                    // Right Column - Scrollable lists
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          // Requirement section - Fixed
                          Padding(
                            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                            child: _buildRequirementSection(),
                          ),
                          
                          // Dynamic selection - Scrollable
                          if (_requiresClassSelection || _requiresLessonSelection)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppDimensions.paddingLarge,
                                  0,
                                  AppDimensions.paddingLarge,
                                  AppDimensions.paddingLarge,
                                ),
                                child: _requiresClassSelection
                                    ? _buildClassMultiSelect()
                                    : _buildLessonMultiSelect(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Actions - Fixed
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radiusLarge),
          topRight: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: const Icon(Icons.flag, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: AppDimensions.marginMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Chỉnh sửa nhiệm vụ' : 'Tạo nhiệm vụ mới',
                  style: AppTextStyles.heading2.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isEditing
                      ? 'Cập nhật thông tin nhiệm vụ hiện có'
                      : 'Tạo nhiệm vụ mới cho người dùng hoàn thành',
                  style: AppTextStyles.body3.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }


  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTextStyles.heading3.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Thông tin cơ bản', Icons.info_outline),
        const SizedBox(height: AppDimensions.marginMedium),
        
        // Title
        TextFormField(
          controller: _titleController,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: _buildInputDecoration(
            label: 'Tiêu đề *',
            hint: 'Hoàn thành 5 bài học trong tuần',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Vui lòng nhập tiêu đề';
            }
            if (value.trim().length < 3) {
              return 'Tối thiểu 3 ký tự';
            }
            return null;
          },
        ),
        const SizedBox(height: AppDimensions.marginMedium),

        // Description
        TextFormField(
          controller: _descriptionController,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: _buildInputDecoration(
            label: 'Mô tả *',
            hint: 'Mô tả chi tiết về nhiệm vụ',
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Vui lòng nhập mô tả';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildScopeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Loại & Phạm vi', Icons.category_outlined),
        const SizedBox(height: AppDimensions.marginMedium),

        // Type & Scope in row
        Row(
          children: [
            Expanded(
              child: _buildDropdown<MissionType>(
                label: 'Loại *',
                value: _selectedType,
                items: MissionType.values,
                itemBuilder: (type) => type.displayName,
                onChanged: (value) {
                  if (value != null) setState(() => _selectedType = value);
                },
              ),
            ),
            const SizedBox(width: AppDimensions.marginMedium),
            Expanded(
              child: _buildDropdown<MissionScope>(
                label: 'Phạm vi *',
                value: _selectedScope,
                items: MissionScope.values,
                itemBuilder: (scope) => scope.displayName,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedScope = value;
                      if (!_requiresClassSelection) _selectedClasses.clear();
                      if (!_requiresLessonSelection) _selectedLessons.clear();
                    });
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.marginMedium),

        // Multi-select Classes
        if (_requiresClassSelection) _buildClassMultiSelect(),
        
        // Multi-select Lessons
        if (_requiresLessonSelection) _buildLessonMultiSelect(),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) itemBuilder,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: DropdownButtonFormField<T>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        dropdownColor: AppColors.cardBackground,
        style: AppTextStyles.body1,
        icon: const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(itemBuilder(item)),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }


  Widget _buildRequirementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Yêu cầu & Phần thưởng', Icons.emoji_events_outlined),
        const SizedBox(height: AppDimensions.marginMedium),

        // Info box
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline, color: AppColors.info, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'VD: complete_lessons, study_cards, earn_xp',
                  style: AppTextStyles.body3.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.marginMedium),

        // Requirement Type & Value
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _requirementTypeController,
                style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
                decoration: _buildInputDecoration(
                  label: 'Loại *',
                  hint: 'complete_lessons',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Bắt buộc';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: AppDimensions.marginSmall),
            Expanded(
              child: TextFormField(
                controller: _requirementValueController,
                style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
                decoration: _buildInputDecoration(
                  label: 'Số lượng *',
                  hint: '5',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Bắt buộc';
                  }
                  final intValue = int.tryParse(value);
                  if (intValue == null || intValue <= 0) {
                    return '> 0';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.marginMedium),

        // XP Reward
        TextFormField(
          controller: _xpRewardController,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: _buildInputDecoration(
            label: 'XP thưởng *',
            hint: '100',
            suffixIcon: Container(
              padding: const EdgeInsets.all(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'XP',
                  style: AppTextStyles.body3.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Bắt buộc';
            }
            final intValue = int.tryParse(value);
            if (intValue == null || intValue < 0) {
              return '≥ 0';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Cài đặt', Icons.settings_outlined),
        const SizedBox(height: AppDimensions.marginMedium),

        // Switches
        Container(
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              _buildSwitchTile(
                title: 'Tính vào streak',
                subtitle: 'Nhiệm vụ này có tính vào chuỗi ngày học không?',
                value: _streakEligible,
                activeColor: AppColors.warning,
                icon: Icons.local_fire_department,
                onChanged: (value) => setState(() => _streakEligible = value),
              ),
              const Divider(color: AppColors.borderLight, height: 1),
              _buildSwitchTile(
                title: 'Trạng thái hoạt động',
                subtitle: 'Nhiệm vụ có đang hoạt động không?',
                value: _isActive,
                activeColor: AppColors.success,
                icon: Icons.power_settings_new,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Color activeColor,
    required IconData icon,
    required void Function(bool) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: value
                  ? activeColor.withValues(alpha: 0.2)
                  : AppColors.textSecondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: value ? activeColor : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.body3.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: activeColor,
          ),
        ],
      ),
    );
  }


  Widget _buildClassMultiSelect() {
    final classProvider = context.watch<ClassProvider>();
    final allClasses = classProvider.classes;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        children: [
          // Header - Fixed
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: const BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.class_, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Chọn lớp học *',
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (_selectedClasses.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_selectedClasses.length}',
                      style: AppTextStyles.body3.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // List - Scrollable
          Expanded(
            child: _isLoadingClasses
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _classesErrorMessage != null
                    ? Padding(
                        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _classesErrorMessage!,
                              style: AppTextStyles.body2.copyWith(color: AppColors.error),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppDimensions.marginSmall),
                            TextButton.icon(
                              onPressed: _loadClasses,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    : allClasses.isEmpty
                        ? Center(
                            child: Text(
                              'Không có lớp học',
                              style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
                            ),
                          )
                        : ListView.builder(
                            itemCount: allClasses.length,
                            itemBuilder: (context, index) {
                              final classModel = allClasses[index];
                              final isSelected = _selectedClasses.any((c) => c.id == classModel.id);

                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.paddingSmall,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary.withValues(alpha: 0.1)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CheckboxListTile(
                                  dense: true,
                                  title: Text(
                                    classModel.name,
                                    style: AppTextStyles.body2.copyWith(
                                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${classModel.memberCount} TV • ${classModel.lessonCount} BH',
                                    style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary),
                                  ),
                                  value: isSelected,
                                  activeColor: AppColors.primary,
                                  checkColor: Colors.white,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      if (value == true) {
                                        if (!_selectedClasses.any((c) => c.id == classModel.id)) {
                                          _selectedClasses.add(classModel);
                                        }
                                      } else {
                                        _selectedClasses.removeWhere((c) => c.id == classModel.id);
                                      }
                                    });
                                  },
                                ),
                              );
                            },
                          ),
          ),

          // Warning - Fixed
          if (_requiresClassSelection && _selectedClasses.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              decoration: const BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppDimensions.radiusMedium),
                  bottomRight: Radius.circular(AppDimensions.radiusMedium),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: AppColors.error, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Chọn ít nhất 1 lớp',
                    style: AppTextStyles.body3.copyWith(color: AppColors.error),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildLessonMultiSelect() {
    final lessonProvider = context.watch<LessonProvider>();
    final allLessons = lessonProvider.lessons;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        children: [
          // Header - Fixed
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: const BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.menu_book, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Chọn bài học *',
                  style: AppTextStyles.body1.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (_selectedLessons.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_selectedLessons.length}',
                      style: AppTextStyles.body3.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // List - Scrollable
          Expanded(
            child: _isLoadingLessons
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _lessonsErrorMessage != null
                    ? Padding(
                        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _lessonsErrorMessage!,
                              style: AppTextStyles.body2.copyWith(color: AppColors.error),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppDimensions.marginSmall),
                            TextButton.icon(
                              onPressed: _loadLessons,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    : allLessons.isEmpty
                        ? Center(
                            child: Text(
                              'Không có bài học',
                              style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
                            ),
                          )
                        : ListView.builder(
                            itemCount: allLessons.length,
                            itemBuilder: (context, index) {
                              final lessonModel = allLessons[index];
                              final isSelected = _selectedLessons.any((l) => l.id == lessonModel.id);

                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.paddingSmall,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary.withValues(alpha: 0.1)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CheckboxListTile(
                                  dense: true,
                                  title: Text(
                                    lessonModel.title,
                                    style: AppTextStyles.body2.copyWith(
                                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${lessonModel.totalCards} thẻ • ${lessonModel.studyCount} lượt',
                                    style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary),
                                  ),
                                  value: isSelected,
                                  activeColor: AppColors.primary,
                                  checkColor: Colors.white,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      if (value == true) {
                                        if (!_selectedLessons.any((l) => l.id == lessonModel.id)) {
                                          _selectedLessons.add(lessonModel);
                                        }
                                      } else {
                                        _selectedLessons.removeWhere((l) => l.id == lessonModel.id);
                                      }
                                    });
                                  },
                                ),
                              );
                            },
                          ),
          ),

          // Warning - Fixed
          if (_requiresLessonSelection && _selectedLessons.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              decoration: const BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppDimensions.radiusMedium),
                  bottomRight: Radius.circular(AppDimensions.radiusMedium),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: AppColors.error, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Chọn ít nhất 1 bài học',
                    style: AppTextStyles.body3.copyWith(color: AppColors.error),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppDimensions.radiusLarge),
          bottomRight: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
                vertical: AppDimensions.paddingMedium,
              ),
            ),
            child: const Text('Hủy'),
          ),
          const SizedBox(width: AppDimensions.marginMedium),
          ElevatedButton(
            onPressed: _isLoading ? null : _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
                vertical: AppDimensions.paddingMedium,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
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
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_isEditing ? Icons.save : Icons.add, size: 18),
                      const SizedBox(width: 8),
                      Text(_isEditing ? 'Cập nhật' : 'Tạo nhiệm vụ'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_requiresClassSelection && _selectedClasses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất một lớp'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_requiresLessonSelection && _selectedLessons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất một bài học'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final missionProvider = context.read<MissionProvider>();
    bool success = false;

    final classIds = _selectedClasses.map((c) => c.id).toList();
    final lessonIds = _selectedLessons.map((l) => l.id).toList();

    if (_isEditing) {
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

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);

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
        SnackBar(content: Text(message), backgroundColor: AppColors.success),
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
