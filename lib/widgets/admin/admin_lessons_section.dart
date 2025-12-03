import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/lesson_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import 'admin_common_widgets.dart';
import 'admin_lesson_form_dialog.dart';

/// Admin section for managing all lessons
/// Displays list of lessons with create/edit/delete functionality
class AdminLessonsSection extends StatefulWidget {
  const AdminLessonsSection({super.key});

  @override
  State<AdminLessonsSection> createState() => _AdminLessonsSectionState();
}

class _AdminLessonsSectionState extends State<AdminLessonsSection> {
  String _searchQuery = '';
  bool? _filterPublic;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LessonProvider>().fetchLessons();
      context.read<UserProvider>().getAllUsers();
    });
  }

  List<LessonModel> _getFilteredLessons(List<LessonModel> lessons) {
    var filtered = lessons;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((lesson) {
        return lesson.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            lesson.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    if (_filterPublic != null) {
      filtered = filtered.where((lesson) => lesson.isPublic == _filterPublic).toList();
    }

    return filtered;
  }

  String _getCreatorName(String creatorId) {
    final userProvider = context.read<UserProvider>();
    try {
      final user = userProvider.allUsers.firstWhere((u) => u.uid == creatorId);
      return user.displayName;
    } catch (e) {
      return creatorId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lessonProvider = context.watch<LessonProvider>();
    final filteredLessons = _getFilteredLessons(lessonProvider.lessons);

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          decoration: const BoxDecoration(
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
                  const Icon(Icons.library_books, color: AppColors.primary, size: 32),
                  const SizedBox(width: AppDimensions.marginMedium),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quản lý bộ thẻ', style: AppTextStyles.heading1),
                        SizedBox(height: 4),
                        Text('Quản lý tất cả bộ thẻ trong hệ thống', style: AppTextStyles.body2),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: AppDimensions.marginSmall,
                    children: [
                      AdminStatChip(
                        icon: Icons.library_books,
                        label: 'Tổng',
                        value: lessonProvider.lessons.length.toString(),
                        color: AppColors.primary,
                      ),
                      AdminStatChip(
                        icon: Icons.public,
                        label: 'Công khai',
                        value: lessonProvider.lessons.where((l) => l.isPublic).length.toString(),
                        color: AppColors.success,
                      ),
                      AdminStatChip(
                        icon: Icons.lock,
                        label: 'Riêng tư',
                        value: lessonProvider.lessons.where((l) => !l.isPublic).length.toString(),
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
                        hintText: 'Tìm kiếm bộ thẻ...',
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
                    onPressed: () => lessonProvider.fetchLessons(),
                    icon: const Icon(Icons.refresh),
                    color: AppColors.primary,
                    tooltip: 'Tải lại',
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showLessonFormDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo bộ thẻ'),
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
          child: lessonProvider.isLoading && lessonProvider.lessons.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : filteredLessons.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildLessonTable(filteredLessons),
                      ),
                    ),
        ),
      ],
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
        value: _filterPublic,
        hint: const Text('Trạng thái'),
        dropdownColor: AppColors.cardBackground,
        underline: const SizedBox(),
        style: AppTextStyles.body1,
        items: const [
          DropdownMenuItem(value: null, child: Text('Tất cả')),
          DropdownMenuItem(value: true, child: Text('Công khai')),
          DropdownMenuItem(value: false, child: Text('Riêng tư')),
        ],
        onChanged: (value) => setState(() => _filterPublic = value),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.library_books_outlined, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: AppDimensions.marginMedium),
          const Text('Không tìm thấy bộ thẻ', style: AppTextStyles.heading2),
          const SizedBox(height: AppDimensions.marginSmall),
          TextButton.icon(
            onPressed: () => _showLessonFormDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Tạo bộ thẻ đầu tiên'),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonTable(List<LessonModel> lessons) {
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
            children: const [
              AdminTableHeader(text: '#'),
              AdminTableHeader(text: 'Tiêu đề'),
              AdminTableHeader(text: 'Người tạo'),
              AdminTableHeader(text: 'Trạng thái'),
              AdminTableHeader(text: 'Số thẻ'),
              AdminTableHeader(text: 'Lượt học'),
              AdminTableHeader(text: 'Ngày tạo'),
              AdminTableHeader(text: 'Thao tác'),
            ],
          ),
          ...lessons.asMap().entries.map((entry) {
            return _buildTableRow(entry.key + 1, entry.value);
          }),
        ],
      ),
    );
  }

  TableRow _buildTableRow(int index, LessonModel lesson) {
    return TableRow(
      children: [
        AdminTableCell(text: index.toString()),
        AdminTableCell(text: lesson.title, icon: Icons.library_books),
        AdminTableCell(text: _getCreatorName(lesson.creatorId)),
        _buildStatusBadgeCell(lesson.isPublic),
        AdminTableCell(text: lesson.totalCards.toString()),
        AdminTableCell(text: lesson.studyCount.toString()),
        AdminTableCell(text: DateFormat('dd/MM/yyyy').format(lesson.createdAt)),
        _buildActionCell(lesson),
      ],
    );
  }

  Widget _buildStatusBadgeCell(bool isPublic) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingSmall, vertical: 4),
        decoration: BoxDecoration(
          color: isPublic ? AppColors.success.withValues(alpha: 0.1) : AppColors.textSecondary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isPublic ? Icons.public : Icons.lock, size: 14, color: isPublic ? AppColors.success : AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              isPublic ? 'Công khai' : 'Riêng tư',
              style: AppTextStyles.body3.copyWith(
                color: isPublic ? AppColors.success : AppColors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCell(LessonModel lesson) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => _showLessonDetails(lesson),
            icon: const Icon(Icons.info_outline, size: 18),
            color: AppColors.primary,
            tooltip: 'Chi tiết',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
          ),
          IconButton(
            onPressed: () => _showLessonFormDialog(context, lesson: lesson),
            icon: const Icon(Icons.edit, size: 18),
            color: AppColors.warning,
            tooltip: 'Sửa',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
          ),
          IconButton(
            onPressed: () => _showDeleteConfirmation(lesson),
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

  void _showLessonFormDialog(BuildContext context, {LessonModel? lesson}) {
    showDialog(
      context: context,
      builder: (context) => AdminLessonFormDialog(lesson: lesson),
    );
  }

  void _showLessonDetails(LessonModel lesson) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text(lesson.title, style: AppTextStyles.heading2),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AdminDetailRow(label: 'ID', value: lesson.id),
              AdminDetailRow(label: 'Mô tả', value: lesson.description),
              AdminDetailRow(label: 'Người tạo', value: _getCreatorName(lesson.creatorId)),
              AdminDetailRow(label: 'Trạng thái', value: lesson.isPublic ? 'Công khai' : 'Riêng tư'),
              AdminDetailRow(label: 'Số thẻ', value: lesson.totalCards.toString()),
              AdminDetailRow(label: 'Lượt học', value: lesson.studyCount.toString()),
              AdminDetailRow(label: 'Tags', value: lesson.tags.join(', ')),
              if (lesson.shareCode != null) AdminDetailRow(label: 'Mã chia sẻ', value: lesson.shareCode!),
              AdminDetailRow(label: 'Ngày tạo', value: DateFormat('dd/MM/yyyy HH:mm').format(lesson.createdAt)),
              AdminDetailRow(label: 'Cập nhật', value: DateFormat('dd/MM/yyyy HH:mm').format(lesson.updatedAt)),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))],
      ),
    );
  }

  void _showDeleteConfirmation(LessonModel lesson) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Xác nhận xóa', style: AppTextStyles.heading2),
        content: Text('Bạn có chắc chắn muốn xóa bộ thẻ "${lesson.title}"?', style: AppTextStyles.body1),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteLesson(lesson.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _deleteLesson(String lessonId) {
    final lessonProvider = context.read<LessonProvider>();
    lessonProvider.deleteLesson(lessonId).then((success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Đã xóa bộ thẻ thành công' : 'Lỗi: ${lessonProvider.errorMessage}'),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    });
  }
}
