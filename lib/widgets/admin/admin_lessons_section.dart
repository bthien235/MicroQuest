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

class _AdminLessonsSectionState extends State<AdminLessonsSection>
    with AutomaticKeepAliveClientMixin {
  String _searchQuery = '';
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
        context.read<LessonProvider>().fetchLessons();
        context.read<UserProvider>().getAllUsers();
        _isInitialized = true;
      }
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

    return filtered;
  }

  List<LessonModel> _getPaginatedLessons(List<LessonModel> lessons) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(0, lessons.length);
    return lessons.sublist(startIndex, endIndex);
  }

  int _getTotalPages(int totalItems) {
    return (totalItems / _itemsPerPage).ceil().clamp(1, double.infinity).toInt();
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
    super.build(context);
    
    final lessonProvider = context.watch<LessonProvider>();
    final filteredLessons = _getFilteredLessons(lessonProvider.lessons);
    final totalPages = _getTotalPages(filteredLessons.length);
    final paginatedLessons = _getPaginatedLessons(filteredLessons);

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
          icon: Icons.library_books,
          iconColor: AppColors.primary,
          title: 'Quản lý bộ thẻ',
          subtitle: 'Quản lý tất cả bộ thẻ trong hệ thống',
          stats: [
            AdminStatChip(
              icon: Icons.library_books,
              label: 'Tổng',
              value: lessonProvider.lessons.length.toString(),
              color: AppColors.primary,
            ),
          ],
          actions: [
            AdminSearchBar(
              hintText: 'Tìm kiếm bộ thẻ...',
              onChanged: (value) => setState(() {
                _searchQuery = value;
                _currentPage = 1;
              }),
            ),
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
          child: lessonProvider.isLoading && lessonProvider.lessons.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : filteredLessons.isEmpty
                  ? AdminEmptyState(
                      icon: Icons.library_books_outlined,
                      title: 'Không tìm thấy bộ thẻ',
                      actionLabel: 'Tạo bộ thẻ đầu tiên',
                      onAction: () => _showLessonFormDialog(context),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildLessonTable(paginatedLessons),
                      ),
                    ),
        ),
        // Pagination
        if (filteredLessons.isNotEmpty)
          AdminPagination(
            currentPage: _currentPage,
            totalPages: totalPages,
            totalItems: filteredLessons.length,
            itemsPerPage: _itemsPerPage,
            onPageChanged: (page) => setState(() => _currentPage = page),
          ),
      ],
    );
  }

  Widget _buildLessonTable(List<LessonModel> lessons) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    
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
          3: FlexColumnWidth(0.8),
          4: FlexColumnWidth(0.8),
          5: FlexColumnWidth(1.2),
          6: FlexColumnWidth(1.2),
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
              AdminTableHeader(text: 'Người tạo'),
              AdminTableHeader(text: 'Số thẻ'),
              AdminTableHeader(text: 'Lượt học'),
              AdminTableHeader(text: 'Ngày tạo'),
              AdminTableHeader(text: 'Thao tác'),
            ],
          ),
          ...lessons.asMap().entries.map((entry) {
            return _buildTableRow(startIndex + entry.key + 1, entry.value);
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
        AdminTableCell(text: lesson.totalCards.toString()),
        AdminTableCell(text: lesson.studyCount.toString()),
        AdminTableCell(text: DateFormat('dd/MM/yyyy').format(lesson.createdAt)),
        _buildActionCell(lesson),
      ],
    );
  }

  Widget _buildActionCell(LessonModel lesson) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      child: FittedBox(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _showLessonDetails(lesson),
              icon: const Icon(Icons.info_outline, size: AppDimensions.iconSmall + 2),
              color: AppColors.primary,
              tooltip: 'Chi tiết',
              padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: AppDimensions.spaceXSmall),
            IconButton(
              onPressed: () => _showLessonFormDialog(context, lesson: lesson),
              icon: const Icon(Icons.edit, size: AppDimensions.iconSmall + 2),
              color: AppColors.warning,
              tooltip: 'Sửa',
              padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: AppDimensions.spaceXSmall),
            IconButton(
              onPressed: () => _showDeleteConfirmation(lesson),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: AppColors.textWhite),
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
