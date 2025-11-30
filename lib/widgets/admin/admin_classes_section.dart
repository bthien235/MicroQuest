import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/class_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/class_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import 'admin_class_form_dialog.dart';

/// Admin section for managing all classes
/// Displays list of classes with create/edit/delete functionality
class AdminClassesSection extends StatefulWidget {
  const AdminClassesSection({super.key});

  @override
  State<AdminClassesSection> createState() => _AdminClassesSectionState();
}

class _AdminClassesSectionState extends State<AdminClassesSection> {
  String _searchQuery = '';
  bool? _filterActive;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClassProvider>().fetchAllClasses();
      context.read<UserProvider>().getAllUsers();
    });
  }

  List<ClassModel> _getFilteredClasses(List<ClassModel> classes) {
    var filtered = classes;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((c) {
        return c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            c.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    if (_filterActive != null) {
      filtered = filtered.where((c) => c.isActive == _filterActive).toList();
    }

    return filtered;
  }

  String _getTeacherName(String teacherId) {
    final userProvider = context.read<UserProvider>();
    try {
      final user = userProvider.allUsers.firstWhere((u) => u.uid == teacherId);
      return user.displayName;
    } catch (e) {
      return teacherId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final filteredClasses = _getFilteredClasses(classProvider.classes);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          decoration: const BoxDecoration(
            color: AppColors.cardBackground,
            border: Border(bottom: BorderSide(color: AppColors.borderLight, width: 1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.class_, color: AppColors.primary, size: 32),
                  const SizedBox(width: AppDimensions.marginMedium),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quản lý lớp học', style: AppTextStyles.heading1),
                        SizedBox(height: 4),
                        Text('Quản lý tất cả lớp học trong hệ thống', style: AppTextStyles.body2),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: AppDimensions.marginSmall,
                    children: [
                      _buildStatChip(
                        icon: Icons.class_,
                        label: 'Tổng',
                        value: classProvider.classes.length.toString(),
                        color: AppColors.primary,
                      ),
                      _buildStatChip(
                        icon: Icons.check_circle,
                        label: 'Hoạt động',
                        value: classProvider.classes.where((c) => c.isActive).length.toString(),
                        color: AppColors.success,
                      ),
                      _buildStatChip(
                        icon: Icons.cancel,
                        label: 'Tạm dừng',
                        value: classProvider.classes.where((c) => !c.isActive).length.toString(),
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.marginMedium),
              Wrap(
                spacing: AppDimensions.marginMedium,
                runSpacing: AppDimensions.marginSmall,
                children: [
                  SizedBox(
                    width: 400,
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value),
                      style: AppTextStyles.body1,
                      decoration: InputDecoration(
                        hintText: 'Tìm kiếm lớp học...',
                        hintStyle: AppTextStyles.body2.copyWith(color: AppColors.textHint),
                        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                        filled: true,
                        fillColor: AppColors.inputBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  _buildFilterDropdown(),
                  IconButton(
                    onPressed: () => classProvider.fetchAllClasses(),
                    icon: const Icon(Icons.refresh),
                    color: AppColors.primary,
                    tooltip: 'Tải lại',
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showClassFormDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo lớp học'),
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
        Expanded(
          child: classProvider.isLoading && classProvider.classes.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : filteredClasses.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildClassTable(filteredClasses),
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
              Text(value, style: AppTextStyles.heading3.copyWith(color: color)),
              Text(label, style: AppTextStyles.body3.copyWith(color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: DropdownButton<bool?>(
        value: _filterActive,
        hint: const Text('Trạng thái'),
        dropdownColor: AppColors.cardBackground,
        underline: const SizedBox(),
        style: AppTextStyles.body1,
        items: const [
          DropdownMenuItem(value: null, child: Text('Tất cả')),
          DropdownMenuItem(value: true, child: Text('Hoạt động')),
          DropdownMenuItem(value: false, child: Text('Tạm dừng')),
        ],
        onChanged: (value) => setState(() => _filterActive = value),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.class_outlined, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: AppDimensions.marginMedium),
          const Text('Không tìm thấy lớp học', style: AppTextStyles.heading2),
          const SizedBox(height: AppDimensions.marginSmall),
          TextButton.icon(
            onPressed: () => _showClassFormDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Tạo lớp học đầu tiên'),
          ),
        ],
      ),
    );
  }

  Widget _buildClassTable(List<ClassModel> classes) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.paddingLarge),
      constraints: const BoxConstraints(minWidth: 1200),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(0.5),
          1: FlexColumnWidth(2),
          2: FlexColumnWidth(1.5),
          3: FlexColumnWidth(1),
          4: FlexColumnWidth(0.8),
          5: FlexColumnWidth(0.8),
          6: FlexColumnWidth(1.2),
          7: FlexColumnWidth(1.2),
        },
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.borderLight, width: 1),
        ),
        children: [
          TableRow(
            decoration: const BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            children: [
              _buildTableHeader('#'),
              _buildTableHeader('Tên lớp'),
              _buildTableHeader('Giáo viên'),
              _buildTableHeader('Trạng thái'),
              _buildTableHeader('Thành viên'),
              _buildTableHeader('Bộ thẻ'),
              _buildTableHeader('Ngày tạo'),
              _buildTableHeader('Thao tác'),
            ],
          ),
          ...classes.asMap().entries.map((entry) {
            return _buildTableRow(entry.key + 1, entry.value);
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
        style: AppTextStyles.label.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
      ),
    );
  }

  TableRow _buildTableRow(int index, ClassModel classModel) {
    return TableRow(
      children: [
        _buildTableCell(index.toString()),
        _buildTableCell(classModel.name, icon: Icons.class_),
        _buildTableCell(_getTeacherName(classModel.teacherId)),
        _buildStatusBadgeCell(classModel.isActive),
        _buildTableCell(classModel.memberCount.toString()),
        _buildTableCell(classModel.lessonCount.toString()),
        _buildTableCell(DateFormat('dd/MM/yyyy').format(classModel.createdAt)),
        _buildActionCell(classModel),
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
            child: Text(text, style: AppTextStyles.body2, overflow: TextOverflow.ellipsis, maxLines: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadgeCell(bool isActive) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingSmall, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? AppColors.success.withValues(alpha: 0.1) : AppColors.textSecondary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isActive ? Icons.check_circle : Icons.cancel, size: 14, color: isActive ? AppColors.success : AppColors.textSecondary),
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
    );
  }

  Widget _buildActionCell(ClassModel classModel) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => _showClassDetails(classModel),
            icon: const Icon(Icons.info_outline, size: 18),
            color: AppColors.primary,
            tooltip: 'Chi tiết',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
          ),
          IconButton(
            onPressed: () => _showClassFormDialog(context, classModel: classModel),
            icon: const Icon(Icons.edit, size: 18),
            color: AppColors.warning,
            tooltip: 'Sửa',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
          ),
          IconButton(
            onPressed: () => _showDeleteConfirmation(classModel),
            icon: const Icon(Icons.delete, size: 18),
            color: AppColors.error,
            tooltip: 'Xóa',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  void _showClassFormDialog(BuildContext context, {ClassModel? classModel}) {
    showDialog(
      context: context,
      builder: (context) => AdminClassFormDialog(classModel: classModel),
    );
  }

  void _showClassDetails(ClassModel classModel) {
    final userProvider = context.read<UserProvider>();
    final memberNames = classModel.memberIds.map((id) {
      try {
        return userProvider.allUsers.firstWhere((u) => u.uid == id).displayName;
      } catch (e) {
        return id;
      }
    }).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text(classModel.name, style: AppTextStyles.heading2),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('ID', classModel.id),
              _buildDetailRow('Mô tả', classModel.description),
              _buildDetailRow('Giáo viên', _getTeacherName(classModel.teacherId)),
              _buildDetailRow('Trạng thái', classModel.isActive ? 'Hoạt động' : 'Tạm dừng'),
              _buildDetailRow('Số thành viên', classModel.memberCount.toString()),
              _buildDetailRow('Số bộ thẻ', classModel.lessonCount.toString()),
              _buildDetailRow('Thành viên', memberNames.join(', ')),
              if (classModel.shareCode != null) _buildDetailRow('Mã chia sẻ', classModel.shareCode!),
              _buildDetailRow('Ngày tạo', DateFormat('dd/MM/yyyy HH:mm').format(classModel.createdAt)),
              _buildDetailRow('Cập nhật', DateFormat('dd/MM/yyyy HH:mm').format(classModel.updatedAt)),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.marginSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text('$label:', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value.isEmpty ? '-' : value, style: AppTextStyles.body1)),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(ClassModel classModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Xác nhận xóa', style: AppTextStyles.heading2),
        content: Text('Bạn có chắc chắn muốn xóa lớp học "${classModel.name}"?', style: AppTextStyles.body1),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteClass(classModel.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _deleteClass(String classId) {
    final classProvider = context.read<ClassProvider>();
    classProvider.deleteClass(classId).then((success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Đã xóa lớp học thành công' : 'Lỗi: ${classProvider.errorMessage}'),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    });
  }
}
