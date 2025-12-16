import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/level_provider.dart';

/// Dialog để tạo nhiều level cùng lúc
/// Hỗ trợ tạo levels với XP tăng cố định hoặc theo phần trăm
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
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tạo nhiều Level',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            Flexible(
              child: Form(
                key: _formKey,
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
                const SizedBox(height: AppDimensions.spaceSmall),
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
                const SizedBox(height: AppDimensions.spaceSmall),
                _buildPreviewContainer(),
              ],
            ),
          ),
        ),
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                const SizedBox(width: AppDimensions.spaceSmall),
                ElevatedButton(
                  onPressed: _isLoading || _previewLevels.isEmpty ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: AppDimensions.iconMedium,
                          height: AppDimensions.iconMedium,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                          ),
                        )
                      : Text('Tạo ${_previewLevels.length} level'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewContainer() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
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
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              itemCount: _previewLevels.length,
              itemBuilder: (context, index) {
                final level = _previewLevels[index];
                return _buildPreviewItem(level);
              },
            ),
    );
  }

  Widget _buildPreviewItem(Map<String, int> level) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingXSmall),
      child: Row(
        children: [
          Container(
            width: 80,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingSmall,
              vertical: AppDimensions.paddingXSmall,
            ),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppDimensions.chipRadius),
            ),
            child: Text(
              'Level ${level['level']}',
              style: AppTextStyles.body3.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceDefault),
          Text(
            '${level['xpRequired']} XP',
            style: AppTextStyles.body2,
          ),
        ],
      ),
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

