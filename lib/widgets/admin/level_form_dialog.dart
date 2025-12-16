import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/level_provider.dart';

class LevelFormDialog extends StatefulWidget {
  final String? levelId;
  final int? initialLevel;
  final int? initialXpRequired;
  final int? nextLevel; // Level tiếp theo khi tạo mới

  const LevelFormDialog({
    super.key,
    this.levelId,
    this.initialLevel,
    this.initialXpRequired,
    this.nextLevel,
  });

  bool get isEdit => levelId != null;

  @override
  State<LevelFormDialog> createState() => _LevelFormDialogState();
}

class _LevelFormDialogState extends State<LevelFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _xpRequiredController;
  late int _level;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _level = widget.initialLevel ?? widget.nextLevel ?? 1;
    _xpRequiredController = TextEditingController(
      text: widget.initialXpRequired?.toString() ?? '',
    );

    // Gợi ý XP dựa trên level trước đó
    if (!widget.isEdit && widget.initialXpRequired == null) {
      _suggestXp();
    }
  }

  void _suggestXp() {
    final provider = context.read<LevelProvider>();
    if (provider.levels.isNotEmpty) {
      final lastLevel = provider.levels.last;
      // Gợi ý XP = XP level trước + 100 (hoặc tăng 20%)
      final suggestedXp = lastLevel.xpRequired + 100;
      _xpRequiredController.text = suggestedXp.toString();
    } else {
      // Level 1 mặc định XP = 0
      _xpRequiredController.text = _level == 1 ? '0' : '100';
    }
  }

  @override
  void dispose() {
    _xpRequiredController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final xpRequired = int.parse(_xpRequiredController.text);
      final provider = context.read<LevelProvider>();

      if (widget.isEdit) {
        await provider.updateLevel(widget.levelId!, _level, xpRequired);
      } else {
        await provider.createLevel(_level, xpRequired);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEdit
                  ? 'Đã cập nhật Level $_level thành công'
                  : 'Đã thêm Level $_level thành công',
            ),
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
    final provider = context.watch<LevelProvider>();
    final previousLevel = provider.levels.isNotEmpty
        ? provider.levels.last
        : null;

    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: Text(
        widget.isEdit ? 'Sửa Level $_level' : 'Thêm Level $_level',
        style: AppTextStyles.heading2,
      ),
      content: Form(
        key: _formKey,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hiển thị level (không cho sửa khi tạo mới)
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.military_tech,
                      color: AppColors.warning,
                      size: 24,
                    ),
                    const SizedBox(width: AppDimensions.spaceMedium),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Level $_level',
                          style: AppTextStyles.heading3.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                        if (!widget.isEdit)
                          Text(
                            'Level tiếp theo trong hệ thống',
                            style: AppTextStyles.body3.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.marginMedium),

              // Thông tin level trước (nếu có)
              if (previousLevel != null && !widget.isEdit) ...[
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                  decoration: BoxDecoration(
                    color: AppColors.inputBackground,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.textSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Level ${previousLevel.level} yêu cầu ${previousLevel.xpRequired} XP',
                        style: AppTextStyles.body3.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.marginMedium),
              ],

              // Input XP
              TextFormField(
                controller: _xpRequiredController,
                style: AppTextStyles.body1,
                decoration: InputDecoration(
                  labelText: 'XP Yêu Cầu',
                  labelStyle: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  hintText: 'Nhập tổng XP cần để đạt level này',
                  hintStyle: AppTextStyles.body2.copyWith(
                    color: AppColors.textHint,
                  ),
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
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                    borderSide: const BorderSide(color: AppColors.error),
                  ),
                  suffixText: 'XP',
                  suffixStyle: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập XP yêu cầu';
                  }
                  final xp = int.tryParse(value);
                  if (xp == null || xp < 0) {
                    return 'XP phải là số không âm';
                  }
                  // Kiểm tra XP phải lớn hơn level trước
                  if (!widget.isEdit && previousLevel != null) {
                    if (xp <= previousLevel.xpRequired) {
                      return 'XP phải lớn hơn ${previousLevel.xpRequired}';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.marginSmall),

              // Gợi ý nhanh
              if (!widget.isEdit && previousLevel != null) ...[
                Text(
                  'Gợi ý nhanh:',
                  style: AppTextStyles.body3.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildSuggestionChip(
                      '+50 XP',
                      previousLevel.xpRequired + 50,
                    ),
                    _buildSuggestionChip(
                      '+100 XP',
                      previousLevel.xpRequired + 100,
                    ),
                    _buildSuggestionChip(
                      '+200 XP',
                      previousLevel.xpRequired + 200,
                    ),
                    _buildSuggestionChip(
                      '+20%',
                      (previousLevel.xpRequired * 1.2).round(),
                    ),
                    _buildSuggestionChip(
                      '+50%',
                      (previousLevel.xpRequired * 1.5).round(),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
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
              : Text(widget.isEdit ? 'Cập nhật' : 'Thêm'),
        ),
      ],
    );
  }

  Widget _buildSuggestionChip(String label, int xpValue) {
    return ActionChip(
      label: Text(
        '$label ($xpValue)',
        style: AppTextStyles.body3.copyWith(
          color: AppColors.primary,
        ),
      ),
      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
      side: BorderSide(
        color: AppColors.primary.withValues(alpha: 0.3),
      ),
      onPressed: () {
        _xpRequiredController.text = xpValue.toString();
      },
    );
  }
}
