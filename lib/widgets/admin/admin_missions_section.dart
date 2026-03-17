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
import 'admin_common_widgets.dart';
import 'mission_form_dialog.dart';

/// Admin section for managing missions
/// Displays list of missions with create/edit/delete functionality
class AdminMissionsSection extends StatefulWidget {
  const AdminMissionsSection({super.key});

  @override
  State<AdminMissionsSection> createState() => _AdminMissionsSectionState();
}

class _AdminMissionsSectionState extends State<AdminMissionsSection>
    with AutomaticKeepAliveClientMixin {
  String _searchQuery = '';
  MissionType? _filterType;
  MissionScope? _filterScope;
  bool? _filterActive;
  int _currentPage = 1;
  static const int _itemsPerPage = 10;
  bool _isInitialized = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isInitialized) {
        context.read<MissionProvider>().getAllMissions();
        context.read<ClassProvider>().fetchAllClasses();
        context.read<LessonProvider>().fetchLessons();
        _isInitialized = true;
      }
    });
  }

  List<MissionModel> _getFilteredMissions(List<MissionModel> missions) {
    var filtered = missions;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((mission) {
        return mission.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            mission.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    if (_filterType != null) {
      filtered = filtered.where((mission) => mission.type == _filterType).toList();
    }

    if (_filterScope != null) {
      filtered = filtered.where((mission) => mission.scope == _filterScope).toList();
    }

    if (_filterActive != null) {
      filtered = filtered.where((mission) => mission.isActive == _filterActive).toList();
    }

    return filtered;
  }

  List<MissionModel> _getPaginatedMissions(List<MissionModel> missions) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(0, missions.length);
    return missions.sublist(startIndex, endIndex);
  }

  int _getTotalPages(int totalItems) {
    return (totalItems / _itemsPerPage).ceil().clamp(1, double.infinity).toInt();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final missionProvider = context.watch<MissionProvider>();
    final filteredMissions = _getFilteredMissions(missionProvider.missions);
    final totalPages = _getTotalPages(filteredMissions.length);
    final paginatedMissions = _getPaginatedMissions(filteredMissions);

    // Reset page if out of bounds
    if (_currentPage > totalPages && totalPages > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _currentPage = totalPages);
      });
    }

    return Column(
      children: [
        // Header
        AdminSectionHeader(
          icon: Icons.flag,
          iconColor: AppColors.primary,
          title: 'Quản lý nhiệm vụ',
          subtitle: 'Tạo và quản lý các nhiệm vụ cho người dùng',
          stats: [
            AdminStatChip(
              icon: Icons.flag,
              label: 'Tổng',
              value: missionProvider.missions.length.toString(),
              color: AppColors.primary,
            ),
            AdminStatChip(
              icon: Icons.check_circle,
              label: 'Đang hoạt động',
              value: missionProvider.missions.where((m) => m.isActive).length.toString(),
              color: AppColors.success,
            ),
            AdminStatChip(
              icon: Icons.cancel,
              label: 'Tạm dừng',
              value: missionProvider.missions.where((m) => !m.isActive).length.toString(),
              color: AppColors.textSecondary,
            ),
          ],
          actions: [
            AdminSearchBar(
              hintText: 'Tìm kiếm nhiệm vụ...',
              onChanged: (value) => setState(() {
                _searchQuery = value;
                _currentPage = 1;
              }),
            ),
            _buildFilterDropdown<MissionType>(
              value: _filterType,
              hint: 'Loại',
              items: MissionType.values,
              itemBuilder: (type) => Text(type.displayName),
              onChanged: (value) => setState(() {
                _filterType = value;
                _currentPage = 1;
              }),
            ),
            _buildFilterDropdown<MissionScope>(
              value: _filterScope,
              hint: 'Phạm vi',
              items: MissionScope.values,
              itemBuilder: (scope) => Text(scope.displayName),
              onChanged: (value) => setState(() {
                _filterScope = value;
                _currentPage = 1;
              }),
            ),
            _buildFilterDropdown<bool>(
              value: _filterActive,
              hint: 'Trạng thái',
              items: const [true, false],
              itemBuilder: (active) => Text(active ? 'Đang hoạt động' : 'Tạm dừng'),
              onChanged: (value) => setState(() {
                _filterActive = value;
                _currentPage = 1;
              }),
            ),
            IconButton(
              onPressed: () => missionProvider.getAllMissions(),
              icon: const Icon(Icons.refresh),
              color: AppColors.primary,
              tooltip: 'Tải lại',
            ),
            ElevatedButton.icon(
              onPressed: () => _showMissionFormDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Tạo nhiệm vụ'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingLarge,
                  vertical: AppDimensions.paddingMedium,
                ),
              ),
            ),
          ],
        ),
        // Content
        Expanded(
          child: missionProvider.isLoading && missionProvider.missions.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : filteredMissions.isEmpty
                  ? AdminEmptyState(
                      icon: Icons.flag_outlined,
                      title: 'Không tìm thấy nhiệm vụ',
                      actionLabel: missionProvider.missions.isEmpty ? 'Tạo nhiệm vụ đầu tiên' : null,
                      onAction: missionProvider.missions.isEmpty ? () => _showMissionFormDialog(context) : null,
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildMissionTable(paginatedMissions),
                      ),
                    ),
        ),
        // Pagination
        if (filteredMissions.isNotEmpty)
          AdminPagination(
            currentPage: _currentPage,
            totalPages: totalPages,
            totalItems: filteredMissions.length,
            itemsPerPage: _itemsPerPage,
            onPageChanged: (page) => setState(() => _currentPage = page),
          ),
      ],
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
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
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
          DropdownMenuItem<T?>(value: null, child: Text('Tất cả $hint')),
          ...items.map((item) => DropdownMenuItem<T?>(value: item, child: itemBuilder(item))),
        ],
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildMissionTable(List<MissionModel> missions) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    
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
          0: FlexColumnWidth(0.5),
          1: FlexColumnWidth(2),
          2: FlexColumnWidth(1),
          3: FlexColumnWidth(1),
          4: FlexColumnWidth(1.5),
          5: FlexColumnWidth(0.8),
          6: FlexColumnWidth(1),
          7: FlexColumnWidth(1.2),
          8: FlexColumnWidth(1.2),
        },
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.borderLight, width: 1),
        ),
        children: [
          const TableRow(
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            children: [
              AdminTableHeader(text: '#'),
              AdminTableHeader(text: 'Tiêu đề'),
              AdminTableHeader(text: 'Loại'),
              AdminTableHeader(text: 'Phạm vi'),
              AdminTableHeader(text: 'Yêu cầu'),
              AdminTableHeader(text: 'XP'),
              AdminTableHeader(text: 'Trạng thái'),
              AdminTableHeader(text: 'Ngày tạo'),
              AdminTableHeader(text: 'Thao tác'),
            ],
          ),
          ...missions.asMap().entries.map((entry) {
            return _buildTableRow(startIndex + entry.key + 1, entry.value);
          }),
        ],
      ),
    );
  }

  TableRow _buildTableRow(int index, MissionModel mission) {
    return TableRow(
      children: [
        AdminTableCell(text: index.toString()),
        AdminTableCell(text: mission.title, icon: Icons.flag),
        AdminTableCell(text: mission.type.displayName),
        AdminTableCell(text: mission.scope.displayName),
        AdminTableCell(text: '${mission.requirementType}: ${mission.requirementValue}'),
        AdminTableCell(text: mission.xpReward.toString()),
        _buildStatusBadgeCell(mission.isActive),
        AdminTableCell(text: DateFormat('dd/MM/yyyy').format(mission.createdAt)),
        _buildActionCell(mission),
      ],
    );
  }

  Widget _buildStatusBadgeCell(bool isActive) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: AdminStatusBadge(isActive: isActive),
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
              icon: const Icon(Icons.info_outline, size: AppDimensions.iconSmall + 2),
              color: AppColors.primary,
              tooltip: 'Chi tiết',
              padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: AppDimensions.spaceXSmall),
            IconButton(
              onPressed: () => _showMissionFormDialog(context, mission: mission),
              icon: const Icon(Icons.edit, size: AppDimensions.iconSmall + 2),
              color: AppColors.warning,
              tooltip: 'Sửa',
              padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: AppDimensions.spaceXSmall),
            IconButton(
              onPressed: () => _showDeleteConfirmation(mission),
              icon: const Icon(Icons.delete, size: AppDimensions.iconSmall + 2),
              color: AppColors.error,
              tooltip: 'Xóa',
              padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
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
    final classProvider = context.read<ClassProvider>();
    final lessonProvider = context.read<LessonProvider>();
    
    List<String> classNames = [];
    List<String> lessonNames = [];
    
    if (mission.classIds.isNotEmpty) {
      for (final classId in mission.classIds) {
        try {
          final classModel = classProvider.classes.firstWhere((c) => c.id == classId);
          classNames.add(classModel.name);
        } catch (e) {
          classNames.add(classId);
        }
      }
    }
    
    if (mission.lessonIds.isNotEmpty) {
      for (final lessonId in mission.lessonIds) {
        try {
          final lessonModel = lessonProvider.lessons.firstWhere((l) => l.id == lessonId);
          lessonNames.add(lessonModel.title);
        } catch (e) {
          lessonNames.add(lessonId);
        }
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text(mission.title, style: AppTextStyles.heading2),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AdminDetailRow(label: 'Mô tả', value: mission.description),
              AdminDetailRow(label: 'Loại', value: mission.type.displayName),
              AdminDetailRow(label: 'Phạm vi', value: mission.scope.displayName),
              if (classNames.isNotEmpty)
                AdminDetailRow(label: 'Lớp học (${classNames.length})', value: classNames.join(', ')),
              if (lessonNames.isNotEmpty)
                AdminDetailRow(label: 'Bài học (${lessonNames.length})', value: lessonNames.join(', ')),
              AdminDetailRow(label: 'Loại yêu cầu', value: mission.requirementType),
              AdminDetailRow(label: 'Giá trị yêu cầu', value: mission.requirementValue.toString()),
              AdminDetailRow(label: 'XP thưởng', value: mission.xpReward.toString()),
              AdminDetailRow(label: 'Tính streak', value: mission.streakEligible ? 'Có' : 'Không'),
              AdminDetailRow(label: 'Trạng thái', value: mission.isActive ? 'Đang hoạt động' : 'Tạm dừng'),
              AdminDetailRow(label: 'Ngày tạo', value: DateFormat('dd/MM/yyyy HH:mm').format(mission.createdAt)),
              AdminDetailRow(label: 'Cập nhật', value: DateFormat('dd/MM/yyyy HH:mm').format(mission.updatedAt)),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))],
      ),
    );
  }

  void _showDeleteConfirmation(MissionModel mission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Xác nhận xóa', style: AppTextStyles.heading2),
        content: Text('Bạn có chắc chắn muốn xóa nhiệm vụ "${mission.title}"?', style: AppTextStyles.body1),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteMission(mission.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: AppColors.textWhite),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _deleteMission(String missionId) {
    final missionProvider = context.read<MissionProvider>();
    missionProvider.deleteMission(missionId).then((success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Đã xóa nhiệm vụ thành công' : 'Lỗi: ${missionProvider.errorMessage}'),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    });
  }
}
