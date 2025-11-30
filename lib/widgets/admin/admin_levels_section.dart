import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/level_provider.dart';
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
                  _buildStatChip(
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
            children: [
              _buildTableHeader('#'),
              _buildTableHeader('Level'),
              _buildTableHeader('XP Yêu Cầu'),
              _buildTableHeader('XP Để Lên Level'),
              _buildTableHeader('Thao Tác'),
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

  TableRow _buildTableRow(
    int index,
    dynamic level,
    int? xpToNextLevel,
  ) {
    return TableRow(
      children: [
        _buildTableCell(index.toString()),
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
        _buildTableCell('${level.xpRequired} XP'),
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

  Widget _buildTableCell(String text) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Text(
        text,
        style: AppTextStyles.body2,
      ),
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

/// Dialog để tạo nhiều level cùng lúc
class BulkLevelCreateDialog extends StatefulWidget {
  final int startLevel;

  const BulkLevelCreateDialog({super.key, required this.startLevel});

  @override
  State<BulkLevelCreateDialog> createState() => _BulkLevelCreateDialogState();
}

class _BulkLevelCreateDialogState extends State<BulkLevelCreateDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _countController;
  late final TextEditingController _baseXpController;
  late final TextEditingController _incrementController;

  String _incrementType = 'fixed'; // 'fixed' hoặc 'percentage'
  bool _isLoading = false;
  List<Map<String, int>> _previewLevels = [];

  @override
  void initState() {
    super.initState();
    _countController = TextEditingController(text: '10');
    _baseXpController = TextEditingController(text: '100');
    _incrementController = TextEditingController(text: '100');
    _updatePreview();
  }

  @override
  void dispose() {
    _countController.dispose();
    _baseXpController.dispose();
    _incrementController.dispose();
    super.dispose();
  }

  void _updatePreview() {
    final count = int.tryParse(_countController.text) ?? 0;
    final baseXp = int.tryParse(_baseXpController.text) ?? 0;
    final increment = int.tryParse(_incrementController.text) ?? 0;

    if (count <= 0 || count > 100) {
      setState(() => _previewLevels = []);
      return;
    }

    final provider = context.read<LevelProvider>();
    final lastXp = provider.levels.isNotEmpty
        ? provider.levels.last.xpRequired
        : 0;

    List<Map<String, int>> levels = [];
    int currentXp = lastXp;

    for (int i = 0; i < count; i++) {
      final level = widget.startLevel + i;

      if (i == 0) {
        currentXp = lastXp + baseXp;
      } else {
        if (_incrementType == 'fixed') {
          currentXp += increment;
        } else {
          // Percentage increase
          currentXp += (currentXp * increment / 100).round();
        }
      }

      levels.add({'level': level, 'xpRequired': currentXp});
    }

    setState(() => _previewLevels = levels);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_previewLevels.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final provider = context.read<LevelProvider>();

      for (final levelData in _previewLevels) {
        await provider.createLevel(
          levelData['level']!,
          levelData['xpRequired']!,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã tạo ${_previewLevels.length} level thành công'),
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
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: const Text(
        'Tạo nhiều Level',
        style: AppTextStyles.heading2,
      ),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bắt đầu từ Level ${widget.startLevel}',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // Số lượng level
                _buildTextField(
                  controller: _countController,
                  label: 'Số lượng level cần tạo',
                  hint: 'VD: 10',
                  validator: (value) {
                    final count = int.tryParse(value ?? '');
                    if (count == null || count < 1 || count > 100) {
                      return 'Nhập số từ 1 đến 100';
                    }
                    return null;
                  },
                  onChanged: (_) => _updatePreview(),
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // XP cơ bản cho level đầu tiên
                _buildTextField(
                  controller: _baseXpController,
                  label: 'XP thêm cho level đầu tiên',
                  hint: 'VD: 100',
                  validator: (value) {
                    final xp = int.tryParse(value ?? '');
                    if (xp == null || xp < 0) {
                      return 'Nhập số không âm';
                    }
                    return null;
                  },
                  onChanged: (_) => _updatePreview(),
                ),
                const SizedBox(height: AppDimensions.marginMedium),

                // Loại tăng
                Text(
                  'Cách tăng XP cho các level tiếp theo',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text(
                          'Cố định',
                          style: AppTextStyles.body2,
                        ),
                        value: 'fixed',
                        groupValue: _incrementType,
                        activeColor: AppColors.primary,
                        onChanged: (value) {
                          setState(() => _incrementType = value!);
                          _updatePreview();
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text(
                          'Phần trăm',
                          style: AppTextStyles.body2,
                        ),
                        value: 'percentage',
                        groupValue: _incrementType,
                        activeColor: AppColors.primary,
                        onChanged: (value) {
                          setState(() => _incrementType = value!);
                          _updatePreview();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.marginSmall),

                // Giá trị tăng
                _buildTextField(
                  controller: _incrementController,
                  label: _incrementType == 'fixed'
                      ? 'XP tăng thêm mỗi level'
                      : 'Phần trăm tăng mỗi level (%)',
                  hint: _incrementType == 'fixed' ? 'VD: 100' : 'VD: 20',
                  validator: (value) {
                    final increment = int.tryParse(value ?? '');
                    if (increment == null || increment < 0) {
                      return 'Nhập số không âm';
                    }
                    return null;
                  },
                  onChanged: (_) => _updatePreview(),
                ),
                const SizedBox(height: AppDimensions.marginLarge),

                // Preview
                Text(
                  'Xem trước (${_previewLevels.length} level)',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.inputBackground,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: _previewLevels.isEmpty
                      ? const Center(
                          child: Text(
                            'Nhập thông tin để xem trước',
                            style: AppTextStyles.body2,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(
                            AppDimensions.paddingSmall,
                          ),
                          itemCount: _previewLevels.length,
                          itemBuilder: (context, index) {
                            final level = _previewLevels[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 80,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.warning.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Level ${level['level']}',
                                      style: AppTextStyles.body3.copyWith(
                                        color: AppColors.warning,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    '${level['xpRequired']} XP',
                                    style: AppTextStyles.body2,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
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
          onPressed: _isLoading || _previewLevels.isEmpty ? null : _submit,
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
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text('Tạo ${_previewLevels.length} level'),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
    required void Function(String) onChanged,
  }) {
    return TextFormField(
      controller: controller,
      style: AppTextStyles.body1,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        hintText: hint,
        hintStyle: AppTextStyles.body2.copyWith(color: AppColors.textHint),
        filled: true,
        fillColor: AppColors.inputBackground,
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
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
      keyboardType: TextInputType.number,
      validator: validator,
      onChanged: onChanged,
    );
  }
}
