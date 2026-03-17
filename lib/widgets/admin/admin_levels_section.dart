import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/level_provider.dart';
import 'admin_common_widgets.dart';
import 'bulk_level_create_dialog.dart';
import 'level_form_dialog.dart';

class AdminLevelsSection extends StatefulWidget {
  const AdminLevelsSection({super.key});

  @override
  State<AdminLevelsSection> createState() => _AdminLevelsSectionState();
}

class _AdminLevelsSectionState extends State<AdminLevelsSection>
    with AutomaticKeepAliveClientMixin {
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
        context.read<LevelProvider>().fetchAllLevels();
        _isInitialized = true;
      }
    });
  }

  List<dynamic> _getPaginatedLevels(List<dynamic> levels) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(0, levels.length);
    return levels.sublist(startIndex, endIndex);
  }

  int _getTotalPages(int totalItems) {
    return (totalItems / _itemsPerPage).ceil().clamp(1, double.infinity).toInt();
  }

  void _showAddLevelDialog() {
    final provider = context.read<LevelProvider>();
    final nextLevel = provider.levels.isEmpty ? 1 : provider.levels.last.level + 1;

    showDialog(
      context: context,
      builder: (context) => LevelFormDialog(nextLevel: nextLevel),
    );
  }

  void _showBulkCreateDialog() {
    final provider = context.read<LevelProvider>();
    final startLevel = provider.levels.isEmpty ? 1 : provider.levels.last.level + 1;

    showDialog(
      context: context,
      builder: (context) => BulkLevelCreateDialog(startLevel: startLevel),
    );
  }

  void _showEditLevelDialog(String id, int level, int xpRequired) {
    showDialog(
      context: context,
      builder: (context) => LevelFormDialog(
        levelId: id,
        initialLevel: level,
        initialXpRequired: xpRequired,
      ),
    );
  }

  Future<void> _deleteLevel(String id, int level) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Xác nhận xóa', style: AppTextStyles.heading2),
        content: Text(
          'Bạn có chắc muốn xóa Level $level?',
          style: AppTextStyles.body1,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.textWhite,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<LevelProvider>().deleteLevel(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã xóa level thành công'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final provider = context.watch<LevelProvider>();
    final totalPages = _getTotalPages(provider.levels.length);
    final paginatedLevels = _getPaginatedLevels(provider.levels);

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
          icon: Icons.military_tech,
          iconColor: AppColors.warning,
          title: 'Quản lý Level',
          subtitle: 'Cấu hình XP yêu cầu cho từng level',
          stats: [
            AdminStatChip(
              icon: Icons.military_tech,
              label: 'Tổng Level',
              value: provider.levels.length.toString(),
              color: AppColors.warning,
            ),
          ],
          actions: [
            IconButton(
              onPressed: () => provider.fetchAllLevels(),
              icon: const Icon(Icons.refresh),
              color: AppColors.primary,
              tooltip: 'Tải lại',
            ),
            OutlinedButton.icon(
              onPressed: _showBulkCreateDialog,
              icon: const Icon(Icons.playlist_add),
              label: const Text('Tạo nhiều level'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingLarge,
                  vertical: AppDimensions.paddingMedium,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _showAddLevelDialog,
              icon: const Icon(Icons.add),
              label: const Text('Thêm Level'),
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
          child: provider.levelsState.isLoading && provider.levels.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : provider.levelsState.isError
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: AppDimensions.iconHuge,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: AppDimensions.marginMedium),
                          Text(
                            'Lỗi: ${provider.levelsState.errorMessage}',
                            style: AppTextStyles.body1.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    )
                  : provider.levels.isEmpty
                      ? AdminEmptyState(
                          icon: Icons.military_tech_outlined,
                          title: 'Chưa có level nào',
                          actionLabel: 'Tạo nhiều level ngay',
                          onAction: _showBulkCreateDialog,
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: _buildLevelsTable(provider, paginatedLevels),
                          ),
                        ),
        ),
        // Pagination
        if (provider.levels.isNotEmpty)
          AdminPagination(
            currentPage: _currentPage,
            totalPages: totalPages,
            totalItems: provider.levels.length,
            itemsPerPage: _itemsPerPage,
            onPageChanged: (page) => setState(() => _currentPage = page),
          ),
      ],
    );
  }

  Widget _buildLevelsTable(LevelProvider provider, List<dynamic> paginatedLevels) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    
    return Container(
      margin: const EdgeInsets.all(AppDimensions.paddingLarge),
      constraints: const BoxConstraints(minWidth: 800),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(0.5),
          1: FlexColumnWidth(1),
          2: FlexColumnWidth(1.5),
          3: FlexColumnWidth(1.5),
          4: FlexColumnWidth(1),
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
              AdminTableHeader(text: 'Level'),
              AdminTableHeader(text: 'XP Yêu Cầu'),
              AdminTableHeader(text: 'XP Để Lên Level'),
              AdminTableHeader(text: 'Thao Tác'),
            ],
          ),
          ...paginatedLevels.asMap().entries.map((entry) {
            final index = entry.key;
            final level = entry.value;
            final globalIndex = startIndex + index;
            final nextLevel = globalIndex < provider.levels.length - 1
                ? provider.levels[globalIndex + 1]
                : null;
            final int? xpToNextLevel = nextLevel != null
                ? (nextLevel.xpRequired - level.xpRequired) as int
                : null;

            return _buildTableRow(startIndex + index + 1, level, xpToNextLevel);
          }),
        ],
      ),
    );
  }

  TableRow _buildTableRow(
    int index,
    dynamic level,
    int? xpToNextLevel,
  ) {
    return TableRow(
      children: [
        AdminTableCell(text: index.toString()),
        Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingSmall,
                  vertical: AppDimensions.paddingXSmall,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.military_tech,
                      size: AppDimensions.iconSmall,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: AppDimensions.spaceXSmall),
                    Text(
                      'Level ${level.level}',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AdminTableCell(text: '${level.xpRequired} XP'),
        Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: xpToNextLevel != null
              ? Text(
                  '+$xpToNextLevel XP',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.success,
                  ),
                )
              : Text(
                  'Max Level',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
        ),
        _buildActionCell(level),
      ],
    );
  }

  Widget _buildActionCell(dynamic level) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => _showEditLevelDialog(
              level.id,
              level.level,
              level.xpRequired,
            ),
            icon: const Icon(Icons.edit, size: AppDimensions.iconSmall + 2),
            color: AppColors.warning,
            tooltip: 'Sửa',
            padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: AppDimensions.spaceXSmall),
          IconButton(
            onPressed: () => _deleteLevel(level.id, level.level),
            icon: const Icon(Icons.delete, size: AppDimensions.iconSmall + 2),
            color: AppColors.error,
            tooltip: 'Xóa',
            padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
