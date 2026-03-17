import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/mission_model.dart';
import '../../models/class_model.dart';
import '../../models/lesson_model.dart';
import '../../providers/mission_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// Dialog for creating/editing missions - Compact design without scroll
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
  late TextEditingController _requirementValueController;
  late TextEditingController _xpRewardController;

  late MissionType _selectedType;
  late MissionScope _selectedScope;
  late String _selectedRequirementType;
  late bool _streakEligible;
  late bool _isActive;
  bool _isLoading = false;

  List<ClassModel> _selectedClasses = [];
  List<LessonModel> _selectedLessons = [];

  // Requirement types
  static const _requirementTypes = [
    ('flashcard', 'Thẻ ghi nhớ', Icons.style),
    ('learn', 'Học (Quiz)', Icons.school),
    ('test', 'Kiểm tra', Icons.quiz),
    ('match', 'Ghép thẻ', Icons.extension),
    ('game', 'Trò chơi', Icons.rocket_launch),
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.mission?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.mission?.description ?? '',
    );
    _requirementValueController = TextEditingController(
      text: widget.mission?.requirementValue.toString() ?? '1',
    );
    _xpRewardController = TextEditingController(
      text: widget.mission?.xpReward.toString() ?? '10',
    );

    _selectedType = widget.mission?.type ?? MissionType.daily;
    _selectedScope = widget.mission?.scope ?? MissionScope.global;
    _selectedRequirementType = widget.mission?.requirementType ?? 'flashcard';
    _streakEligible = widget.mission?.streakEligible ?? true;
    _isActive = widget.mission?.isActive ?? true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadData();
      if (_isEditing) _preselectItems();
    });
  }

  Future<void> _loadData() async {
    final classProvider = context.read<ClassProvider>();
    final lessonProvider = context.read<LessonProvider>();
    await classProvider.fetchAllClasses();
    await lessonProvider.fetchLessons();
  }

  void _preselectItems() {
    final mission = widget.mission;
    if (mission == null) return;

    final classProvider = context.read<ClassProvider>();
    final lessonProvider = context.read<LessonProvider>();

    if (mission.classIds.isNotEmpty) {
      _selectedClasses = classProvider.classes
          .where((c) => mission.classIds.contains(c.id))
          .toList();
    }

    if (mission.lessonIds.isNotEmpty) {
      _selectedLessons = lessonProvider.lessons
          .where((l) => mission.lessonIds.contains(l.id))
          .toList();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _requirementValueController.dispose();
    _xpRewardController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.mission != null;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.9).clamp(320.0, 600.0);

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: dialogWidth,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildMainContent(),
              const SizedBox(height: 24),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.flag_rounded,
            color: AppColors.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            _isEditing ? 'Chỉnh sửa nhiệm vụ' : 'Tạo nhiệm vụ mới',
            style: AppTextStyles.heading2,
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: AppColors.textSecondary),
          splashRadius: 20,
        ),
      ],
    );
  }

  Widget _buildMainContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row 1: Title
        _buildCompactField(
          controller: _titleController,
          label: 'Tiêu đề',
          hint: 'VD: Học 5 thẻ flashcard',
          validator: (v) => v?.trim().isEmpty == true ? 'Bắt buộc' : null,
        ),
        const SizedBox(height: 12),

        // Row 2: Description
        _buildCompactField(
          controller: _descriptionController,
          label: 'Mô tả',
          hint: 'Mô tả ngắn gọn về nhiệm vụ',
          validator: (v) => v?.trim().isEmpty == true ? 'Bắt buộc' : null,
        ),
        const SizedBox(height: 16),

        // Row 3: Type & Scope
        Row(
          children: [
            Expanded(child: _buildTypeSelector()),
            const SizedBox(width: 12),
            Expanded(child: _buildScopeSelector()),
          ],
        ),
        const SizedBox(height: 16),

        // Row 4: Requirement Type chips
        _buildLabel('Chế độ học'),
        const SizedBox(height: 8),
        _buildRequirementTypeChips(),
        const SizedBox(height: 16),

        // Row 5: Value & XP
        Row(
          children: [
            Expanded(
              child: _buildCompactField(
                controller: _requirementValueController,
                label: 'Số lần',
                hint: '5',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  final val = int.tryParse(v ?? '');
                  return val == null || val <= 0 ? '> 0' : null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCompactField(
                controller: _xpRewardController,
                label: 'XP thưởng',
                hint: '10',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                suffixText: 'XP',
                validator: (v) {
                  final val = int.tryParse(v ?? '');
                  return val == null || val < 0 ? '≥ 0' : null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Row 6: Toggles
        _buildToggles(),

        // Row 7: Class/Lesson selection (if needed)
        if (_selectedScope == MissionScope.classScope) ...[
          const SizedBox(height: 16),
          _buildClassSelector(),
        ],
        if (_selectedScope == MissionScope.lesson) ...[
          const SizedBox(height: 16),
          _buildLessonSelector(),
        ],
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.body2.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildCompactField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? suffixText,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.body2.copyWith(color: AppColors.textHint),
            filled: true,
            fillColor: AppColors.inputBackground,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            suffixText: suffixText,
            suffixStyle: AppTextStyles.body2.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.bold,
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Loại nhiệm vụ'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<MissionType>(
              value: _selectedType,
              isExpanded: true,
              dropdownColor: AppColors.cardBackground,
              style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
              items: MissionType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Row(
                    children: [
                      Icon(
                        _getTypeIcon(type),
                        size: 18,
                        color: _getTypeColor(type),
                      ),
                      const SizedBox(width: 8),
                      Text(type.displayName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScopeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Phạm vi'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<MissionScope>(
              value: _selectedScope,
              isExpanded: true,
              dropdownColor: AppColors.cardBackground,
              style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
              items: MissionScope.values.map((scope) {
                return DropdownMenuItem(
                  value: scope,
                  child: Text(scope.displayName),
                );
              }).toList(),
              onChanged: (v) {
                setState(() {
                  _selectedScope = v!;
                  _selectedClasses.clear();
                  _selectedLessons.clear();
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRequirementTypeChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _requirementTypes.map((type) {
        final isSelected = _selectedRequirementType == type.$1;
        return ChoiceChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                type.$3,
                size: 16,
                color: isSelected ? AppColors.textWhite : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(type.$2),
            ],
          ),
          selected: isSelected,
          onSelected: (_) => setState(() => _selectedRequirementType = type.$1),
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.inputBackground,
          labelStyle: TextStyle(
            color: isSelected ? AppColors.textWhite : AppColors.textPrimary,
            fontSize: 13,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.borderLight,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        );
      }).toList(),
    );
  }

  Widget _buildToggles() {
    return Row(
      children: [
        Expanded(
          child: _buildToggleItem(
            icon: Icons.local_fire_department,
            label: 'Tính streak',
            value: _streakEligible,
            activeColor: AppColors.warning,
            onChanged: (v) => setState(() => _streakEligible = v),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildToggleItem(
            icon: Icons.power_settings_new,
            label: 'Hoạt động',
            value: _isActive,
            activeColor: AppColors.success,
            onChanged: (v) => setState(() => _isActive = v),
          ),
        ),
      ],
    );
  }

  Widget _buildToggleItem({
    required IconData icon,
    required String label,
    required bool value,
    required Color activeColor,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: value
            ? activeColor.withValues(alpha: 0.1)
            : AppColors.inputBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: value
              ? activeColor.withValues(alpha: 0.3)
              : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: value ? activeColor : AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body2.copyWith(
                color: value ? activeColor : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(
            height: 24,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: activeColor,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassSelector() {
    final classProvider = context.watch<ClassProvider>();
    final allClasses = classProvider.classes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildLabel('Chọn lớp học'),
            const Spacer(),
            if (_selectedClasses.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_selectedClasses.length} đã chọn',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: allClasses.isEmpty
              ? const Center(
                  child: Text('Không có lớp học', style: AppTextStyles.caption),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(4),
                  itemCount: allClasses.length,
                  itemBuilder: (context, index) {
                    final classModel = allClasses[index];
                    final isSelected = _selectedClasses.any(
                      (c) => c.id == classModel.id,
                    );
                    return _buildSelectableItem(
                      title: classModel.name,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedClasses.removeWhere(
                              (c) => c.id == classModel.id,
                            );
                          } else {
                            _selectedClasses.add(classModel);
                          }
                        });
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildLessonSelector() {
    final lessonProvider = context.watch<LessonProvider>();
    final allLessons = lessonProvider.lessons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildLabel('Chọn bài học'),
            const Spacer(),
            if (_selectedLessons.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_selectedLessons.length} đã chọn',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: allLessons.isEmpty
              ? const Center(
                  child: Text('Không có bài học', style: AppTextStyles.caption),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(4),
                  itemCount: allLessons.length,
                  itemBuilder: (context, index) {
                    final lesson = allLessons[index];
                    final isSelected = _selectedLessons.any(
                      (l) => l.id == lesson.id,
                    );
                    return _buildSelectableItem(
                      title: lesson.title,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedLessons.removeWhere(
                              (l) => l.id == lesson.id,
                            );
                          } else {
                            _selectedLessons.add(lesson);
                          }
                        });
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSelectableItem({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.textHint,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body2.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Hủy',
            style: AppTextStyles.body1.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.textWhite,
                  ),
                )
              : Text(
                  _isEditing ? 'Cập nhật' : 'Tạo mới',
                  style: AppTextStyles.button.copyWith(color: AppColors.textWhite),
                ),
        ),
      ],
    );
  }

  IconData _getTypeIcon(MissionType type) {
    switch (type) {
      case MissionType.daily:
        return Icons.today;
      case MissionType.oneTime:
        return Icons.looks_one;
      case MissionType.event:
        return Icons.event;
    }
  }

  Color _getTypeColor(MissionType type) {
    switch (type) {
      case MissionType.daily:
        return AppColors.info;
      case MissionType.oneTime:
        return AppColors.success;
      case MissionType.event:
        return AppColors.warning;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate scope-specific selections
    if (_selectedScope == MissionScope.classScope && _selectedClasses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất một lớp học'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedScope == MissionScope.lesson && _selectedLessons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất một bài học'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final missionProvider = context.read<MissionProvider>();
      final classIds = _selectedClasses.map((c) => c.id).toList();
      final lessonIds = _selectedLessons.map((l) => l.id).toList();

      bool success;
      if (_isEditing) {
        success = await missionProvider.updateMission(
          missionId: widget.mission!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          type: _selectedType,
          scope: _selectedScope,
          classIds: classIds,
          lessonIds: lessonIds,
          requirementType: _selectedRequirementType,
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
          classIds: classIds,
          lessonIds: lessonIds,
          requirementType: _selectedRequirementType,
          requirementValue: int.parse(_requirementValueController.text),
          xpReward: int.parse(_xpRewardController.text),
          streakEligible: _streakEligible,
          isActive: _isActive,
        );
      }

      if (mounted) {
        if (success) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEditing ? 'Đã cập nhật nhiệm vụ' : 'Đã tạo nhiệm vụ mới',
              ),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(missionProvider.errorMessage ?? 'Có lỗi xảy ra'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
