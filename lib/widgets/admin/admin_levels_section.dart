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

class _AdminLevelsSectionState extends State<AdminLevelsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LevelProvider>().fetchAllLevels();
    });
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
              foregroundColor: Colors.white,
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
    final provider = context.watch<LevelProvider>();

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
                  const Icon(
                    Icons.military_tech,
                    color: AppColors.warning,
                    size: 32,
                  ),
                  const SizedBox(width: AppDimensions.marginMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quản lý Level',
                          style: AppTextStyles.heading1,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cấu hình XP yêu cầu cho từng level',
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Stats
                  AdminStatChip(
                    icon: Icons.military_tech,
                    label: 'Tổng Level',
                    value: provider.levels.length.toString(),
                    color: AppColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.marginMedium),
              // Actions
              Wrap(
                spacing: AppDimensions.marginMedium,
                runSpacing: AppDimensions.marginSmall,
                children: [
                  // Refresh button
                  IconButton(
                    onPressed: () => provider.fetchAllLevels(),
                    icon: const Icon(Icons.refresh),
                    color: AppColors.primary,
                    tooltip: 'Tải lại',
                  ),
                  // Bulk create button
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
                  // Add single level button
                  ElevatedButton.icon(
                    onPressed: _showAddLevelDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Thêm Level'),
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
                            size: 64,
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
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.military_tech_outlined,
                                size: 64,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: AppDimensions.marginMedium),
                              const Text(
                                'Chưa có level nào',
                                style: AppTextStyles.heading2,
                              ),
                              const SizedBox(height: AppDimensions.marginSmall),
                              TextButton.icon(
                                onPressed: _showBulkCreateDialog,
                                icon: const Icon(Icons.playlist_add),
                                label: const Text('Tạo nhiều level ngay'),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: _buildLevelsTable(provider),
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _buildLevelsTable(LevelProvider provider) {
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
          0: FlexColumnWidth(0.5), // #
          1: FlexColumnWidth(1), // Level
          2: FlexColumnWidth(1.5), // XP Yêu cầu
          3: FlexColumnWidth(1.5), // XP để lên level tiếp
          4: FlexColumnWidth(1), // Thao tác
        },
        border: const TableBorder(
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
            children: const [
              AdminTableHeader(text: '#'),
              AdminTableHeader(text: 'Level'),
              AdminTableHeader(text: 'XP Yêu Cầu'),
              AdminTableHeader(text: 'XP Để Lên Level'),
              AdminTableHeader(text: 'Thao Tác'),
            ],
          ),
          // Rows
          ...provider.levels.asMap().entries.map((entry) {
            final index = entry.key;
            final level = entry.value;
            final nextLevel = index < provider.levels.length - 1
                ? provider.levels[index + 1]
                : null;
            final xpToNextLevel = nextLevel != null
                ? nextLevel.xpRequired - level.xpRequired
                : null;

            return _buildTableRow(index + 1, level, xpToNextLevel);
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
                  vertical: 4,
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
                      size: 16,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 4),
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
            icon: const Icon(Icons.edit, size: 18),
            color: AppColors.warning,
            tooltip: 'Sửa',
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: () => _deleteLevel(level.id, level.level),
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
}
