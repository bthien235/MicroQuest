import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/mission_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../models/mission_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import 'mission_form_dialog.dart';

/// Admin section for managing missions
/// Displays list of missions with create/edit/delete functionality
class AdminMissionsSection extends StatefulWidget {
  const AdminMissionsSection({super.key});

  @override
  State<AdminMissionsSection> createState() => _AdminMissionsSectionState();
}

class _AdminMissionsSectionState extends State<AdminMissionsSection> {
  String _searchQuery = '';
  MissionType? _filterType;
  MissionScope? _filterScope;
  bool? _filterActive;

  @override
  void initState() {
    super.initState();
    // Load missions, classes, và lessons on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MissionProvider>().getAllMissions();
      // Load classes và lessons để hiển thị tên trong chi tiết
      context.read<ClassProvider>().fetchAllClasses();
      context.read<LessonProvider>().fetchLessons();
    });
  }

  List<MissionModel> _getFilteredMissions(List<MissionModel> missions) {
    var filtered = missions;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((mission) {
        return mission.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            mission.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Filter by type
    if (_filterType != null) {
      filtered = filtered.where((mission) => mission.type == _filterType).toList();
    }

    // Filter by scope
    if (_filterScope != null) {
      filtered = filtered.where((mission) => mission.scope == _filterScope).toList();
    }

    // Filter by active status
    if (_filterActive != null) {
      filtered = filtered.where((mission) => mission.isActive == _filterActive).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final missionProvider = context.watch<MissionProvider>();
    final filteredMissions = _getFilteredMissions(missionProvider.missions);

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            border: Border(
              bottom: BorderSide(color: AppColors.borderLight, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.flag,
                    color: AppColors.primary,
                    size: 32,
                  ),
                  const SizedBox(width: AppDimensions.marginMedium),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quản lý nhiệm vụ',
                          style: AppTextStyles.heading1,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tạo và quản lý các nhiệm vụ cho người dùng',
                          style: AppTextStyles.body2,
                        ),
                      ],
                    ),
                  ),
                  // Stats
                  Wrap(
                    spacing: AppDimensions.marginSmall,
                    runSpacing: AppDimensions.marginSmall,
                    children: [
                      _buildStatChip(
                        icon: Icons.flag,
                        label: 'Tổng',
                        value: missionProvider.missions.length.toString(),
                        color: AppColors.primary,
                      ),
                      _buildStatChip(
                        icon: Icons.check_circle,
                        label: 'Đang hoạt động',
                        value: missionProvider.missions
                            .where((m) => m.isActive)
                            .length
                            .toString(),
                        color: AppColors.success,
                      ),
                      _buildStatChip(
                        icon: Icons.cancel,
                        label: 'Tạm dừng',
                        value: missionProvider.missions
                            .where((m) => !m.isActive)
                            .length
                            .toString(),
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.marginMedium),
              // Search and Filter
              Wrap(
                spacing: AppDimensions.marginMedium,
                runSpacing: AppDimensions.marginSmall,
                children: [
                  SizedBox(
                    width: 400,
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      style: AppTextStyles.body1,
                      decoration: InputDecoration(
                        hintText: 'Tìm kiếm nhiệm vụ...',
                        hintStyle: AppTextStyles.body2.copyWith(
                          color: AppColors.textHint,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.textSecondary,
                        ),
                        filled: true,
                        fillColor: AppColors.inputBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMedium,
                          ),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.paddingMedium,
                          vertical: AppDimensions.paddingSmall,
                        ),
                      ),
                    ),
                  ),
                  // Filter by type
                  _buildFilterDropdown<MissionType>(
                    value: _filterType,
                    hint: 'Loại',
                    items: MissionType.values,
                    itemBuilder: (type) => Text(type.displayName),
                    onChanged: (value) {
                      setState(() {
                        _filterType = value;
                      });
                    },
                  ),
                  // Filter by scope
                  _buildFilterDropdown<MissionScope>(
                    value: _filterScope,
                    hint: 'Phạm vi',
                    items: MissionScope.values,
                    itemBuilder: (scope) => Text(scope.displayName),
                    onChanged: (value) {
                      setState(() {
                        _filterScope = value;
                      });
                    },
                  ),
                  // Filter by active status
                  _buildFilterDropdown<bool>(
                    value: _filterActive,
                    hint: 'Trạng thái',
                    items: const [true, false],
                    itemBuilder: (active) => Text(active ? 'Đang hoạt động' : 'Tạm dừng'),
                    onChanged: (value) {
                      setState(() {
                        _filterActive = value;
                      });
                    },
                  ),
                  // Refresh button
                  IconButton(
                    onPressed: () => missionProvider.getAllMissions(),
                    icon: const Icon(Icons.refresh),
                    color: AppColors.primary,
                    tooltip: 'Tải lại',
                  ),
                  // Create button
                  ElevatedButton.icon(
                    onPressed: () => _showMissionFormDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo nhiệm vụ'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingLarge,
                        vertical: AppDimensions.paddingMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Table
        Expanded(
          child: missionProvider.isLoading && missionProvider.missions.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )
              : filteredMissions.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.flag_outlined,
                            size: 64,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: AppDimensions.marginMedium),
                          const Text(
                            'Không tìm thấy nhiệm vụ',
                            style: AppTextStyles.heading2,
                          ),
                          const SizedBox(height: AppDimensions.marginSmall),
                          if (missionProvider.missions.isEmpty)
                            TextButton.icon(
                              onPressed: () => _showMissionFormDialog(context),
                              icon: const Icon(Icons.add),
                              label: const Text('Tạo nhiệm vụ đầu tiên'),
                            ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildMissionTable(filteredMissions),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTextStyles.heading3.copyWith(color: color),
              ),
              Text(
                label,
                style: AppTextStyles.body3.copyWith(color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    required Widget Function(T) itemBuilder,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
      ),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: DropdownButton<T?>(
        value: value,
        hint: Text(hint),
        dropdownColor: AppColors.cardBackground,
        underline: const SizedBox(),
        style: AppTextStyles.body1,
        items: [
          DropdownMenuItem<T?>(
            value: null,
            child: Text('Tất cả $hint'),
          ),
          ...items.map((item) => DropdownMenuItem<T?>(
                value: item,
                child: itemBuilder(item),
              )),
        ],
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildMissionTable(List<MissionModel> missions) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.paddingLarge),
      constraints: const BoxConstraints(minWidth: 1400),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(0.5), // #
          1: FlexColumnWidth(2), // Tiêu đề
          2: FlexColumnWidth(1), // Loại
          3: FlexColumnWidth(1), // Phạm vi
          4: FlexColumnWidth(1.5), // Yêu cầu
          5: FlexColumnWidth(0.8), // XP
          6: FlexColumnWidth(1), // Trạng thái
          7: FlexColumnWidth(1.2), // Ngày tạo
          8: FlexColumnWidth(1.2), // Thao tác
        },
        border: TableBorder(
          horizontalInside: BorderSide(color: AppColors.borderLight, width: 1),
        ),
        children: [
          // Header
          TableRow(
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            children: [
              _buildTableHeader('#'),
              _buildTableHeader('Tiêu đề'),
              _buildTableHeader('Loại'),
              _buildTableHeader('Phạm vi'),
              _buildTableHeader('Yêu cầu'),
              _buildTableHeader('XP'),
              _buildTableHeader('Trạng thái'),
              _buildTableHeader('Ngày tạo'),
              _buildTableHeader('Thao tác'),
            ],
          ),
          // Rows
          ...missions.asMap().entries.map((entry) {
            final index = entry.key;
            final mission = entry.value;
            return _buildTableRow(index + 1, mission);
          }),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Text(
        text,
        style: AppTextStyles.label.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  TableRow _buildTableRow(int index, MissionModel mission) {
    return TableRow(
      children: [
        _buildTableCell(index.toString()),
        _buildTableCell(mission.title, icon: Icons.flag),
        _buildTableCell(mission.type.displayName),
        _buildTableCell(mission.scope.displayName),
        _buildTableCell('${mission.requirementType}: ${mission.requirementValue}'),
        _buildTableCell(mission.xpReward.toString()),
        _buildStatusBadgeCell(mission.isActive),
        _buildTableCell(DateFormat('dd/MM/yyyy').format(mission.createdAt)),
        _buildActionCell(mission),
      ],
    );
  }

  Widget _buildTableCell(String text, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.body2,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadgeCell(bool isActive) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingSmall,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.success.withValues(alpha: 0.1)
                : AppColors.textSecondary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? Icons.check_circle : Icons.cancel,
                size: 14,
                color: isActive ? AppColors.success : AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                isActive ? 'Hoạt động' : 'Tạm dừng',
                style: AppTextStyles.body3.copyWith(
                  color: isActive ? AppColors.success : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCell(MissionModel mission) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      child: FittedBox(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _showMissionDetails(mission),
              icon: const Icon(Icons.info_outline, size: 18),
              color: AppColors.primary,
              tooltip: 'Chi tiết',
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: () => _showMissionFormDialog(context, mission: mission),
              icon: const Icon(Icons.edit, size: 18),
              color: AppColors.warning,
              tooltip: 'Sửa',
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: () => _showDeleteConfirmation(mission),
              icon: const Icon(Icons.delete, size: 18),
              color: AppColors.error,
              tooltip: 'Xóa',
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  void _showMissionFormDialog(BuildContext context, {MissionModel? mission}) {
    showDialog(
      context: context,
      builder: (context) => MissionFormDialog(mission: mission),
    );
  }

  void _showMissionDetails(MissionModel mission) {
    // Lấy tên classes/lessons từ provider
    final classProvider = context.read<ClassProvider>();
    final lessonProvider = context.read<LessonProvider>();
    
    List<String> classNames = [];
    List<String> lessonNames = [];
    
    // Tìm tên classes nếu có classIds (array)
    if (mission.classIds.isNotEmpty) {
      for (final classId in mission.classIds) {
        try {
          final classModel = classProvider.classes.firstWhere(
            (c) => c.id == classId,
          );
          classNames.add(classModel.name);
        } catch (e) {
          classNames.add(classId); // Fallback to ID nếu không tìm thấy
        }
      }
    }
    
    // Tìm tên lessons nếu có lessonIds (array)
    if (mission.lessonIds.isNotEmpty) {
      for (final lessonId in mission.lessonIds) {
        try {
          final lessonModel = lessonProvider.lessons.firstWhere(
            (l) => l.id == lessonId,
          );
          lessonNames.add(lessonModel.title);
        } catch (e) {
          lessonNames.add(lessonId); // Fallback to ID nếu không tìm thấy
        }
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text(
          mission.title,
          style: AppTextStyles.heading2,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Mô tả', mission.description),
              _buildDetailRow('Loại', mission.type.displayName),
              _buildDetailRow('Phạm vi', mission.scope.displayName),
              if (classNames.isNotEmpty)
                _buildDetailRow(
                  'Lớp học (${classNames.length})',
                  classNames.join(', '),
                ),
              if (lessonNames.isNotEmpty)
                _buildDetailRow(
                  'Bài học (${lessonNames.length})',
                  lessonNames.join(', '),
                ),
              _buildDetailRow('Loại yêu cầu', mission.requirementType),
              _buildDetailRow('Giá trị yêu cầu', mission.requirementValue.toString()),
              _buildDetailRow('XP thưởng', mission.xpReward.toString()),
              _buildDetailRow('Tính streak', mission.streakEligible ? 'Có' : 'Không'),
              _buildDetailRow('Trạng thái', mission.isActive ? 'Đang hoạt động' : 'Tạm dừng'),
              _buildDetailRow(
                'Ngày tạo',
                DateFormat('dd/MM/yyyy HH:mm').format(mission.createdAt),
              ),
              _buildDetailRow(
                'Cập nhật',
                DateFormat('dd/MM/yyyy HH:mm').format(mission.updatedAt),
              ),
            ],
          ),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.marginSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label:',
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body1,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(MissionModel mission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text(
          'Xác nhận xóa',
          style: AppTextStyles.heading2,
        ),
        content: Text(
          'Bạn có chắc chắn muốn xóa nhiệm vụ "${mission.title}"?',
          style: AppTextStyles.body1,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteMission(mission.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _deleteMission(String missionId) {
    final missionProvider = context.read<MissionProvider>();

    missionProvider.deleteMission(missionId).then((success) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã xóa nhiệm vụ thành công'),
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
    });
  }
}
