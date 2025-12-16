import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import '../../services/seed_data_service.dart';

/// Widget để tạo dữ liệu mẫu từ Admin Dashboard
class AdminSeedDataSection extends StatefulWidget {
  const AdminSeedDataSection({super.key});

  @override
  State<AdminSeedDataSection> createState() => _AdminSeedDataSectionState();
}

class _AdminSeedDataSectionState extends State<AdminSeedDataSection> {
  final SeedDataService _seedService = SeedDataService();
  bool _isLoading = false;
  String _result = '';

  // Options
  bool _seedLevels = true;
  bool _seedUsers = true;
  bool _seedLessons = true;
  bool _seedClasses = true;
  bool _seedMissions = true;
  int _userCount = 20;

  Future<void> _seedData() async {
    setState(() {
      _isLoading = true;
      _result = '';
    });

    final result = await _seedService.seedAll(
      userCount: _userCount,
      seedLevels: _seedLevels,
      seedUsers: _seedUsers,
      seedLessons: _seedLessons,
      seedClasses: _seedClasses,
      seedMissions: _seedMissions,
    );

    setState(() {
      _isLoading = false;
      _result = result;
    });
  }

  Future<void> _clearSeedData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Xác nhận xóa', style: AppTextStyles.heading2),
        content: const Text(
          'Bạn có chắc muốn xóa tất cả dữ liệu mẫu (có prefix "seed_")?',
          style: AppTextStyles.body1,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
      _result = '';
    });

    final result = await _seedService.clearSeedData();

    setState(() {
      _isLoading = false;
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.data_array, color: AppColors.primary, size: 28),
              const SizedBox(width: AppDimensions.marginSmall),
              const Text('Tạo dữ liệu mẫu', style: AppTextStyles.heading2),
              const Spacer(),
              if (_isLoading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.marginMedium),

          // Description
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              border: Border.all(color: AppColors.info.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.info),
                const SizedBox(width: AppDimensions.marginSmall),
                Expanded(
                  child: Text(
                    'Tạo dữ liệu mẫu để test ứng dụng. Dữ liệu sẽ có prefix "seed_" để dễ phân biệt và xóa.',
                    style: AppTextStyles.body2.copyWith(color: AppColors.info),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.marginLarge),

          // Options
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tùy chọn', style: AppTextStyles.heading3),
                const SizedBox(height: AppDimensions.marginMedium),

                // User count slider
                Row(
                  children: [
                    const Text('Số lượng users:', style: AppTextStyles.body1),
                    const SizedBox(width: AppDimensions.marginMedium),
                    Expanded(
                      child: Slider(
                        value: _userCount.toDouble(),
                        min: 5,
                        max: 50,
                        divisions: 9,
                        label: _userCount.toString(),
                        onChanged: (value) => setState(() => _userCount = value.toInt()),
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text('$_userCount', style: AppTextStyles.body1),
                    ),
                  ],
                ),

                const Divider(),

                // Checkboxes
                _buildCheckbox('Level Configs (1-50)', _seedLevels, (v) => setState(() => _seedLevels = v!)),
                _buildCheckbox('Users (với XP, streak ngẫu nhiên)', _seedUsers, (v) => setState(() => _seedUsers = v!)),
                _buildCheckbox('Lessons (với flashcards)', _seedLessons, (v) => setState(() => _seedLessons = v!)),
                _buildCheckbox('Classes (với members)', _seedClasses, (v) => setState(() => _seedClasses = v!)),
                _buildCheckbox('Missions (daily + one-time)', _seedMissions, (v) => setState(() => _seedMissions = v!)),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.marginLarge),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _seedData,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Tạo dữ liệu mẫu'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingMedium),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.marginMedium),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _clearSeedData,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Xóa dữ liệu mẫu'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingMedium),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.marginLarge),

          // Result
          if (_result.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              decoration: BoxDecoration(
                color: _result.startsWith('Lỗi')
                    ? AppColors.error.withOpacity(0.1)
                    : AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                border: Border.all(
                  color: _result.startsWith('Lỗi')
                      ? AppColors.error.withOpacity(0.3)
                      : AppColors.success.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _result.startsWith('Lỗi') ? Icons.error_outline : Icons.check_circle_outline,
                        color: _result.startsWith('Lỗi') ? AppColors.error : AppColors.success,
                      ),
                      const SizedBox(width: AppDimensions.marginSmall),
                      Text(
                        _result.startsWith('Lỗi') ? 'Có lỗi xảy ra' : 'Hoàn thành',
                        style: AppTextStyles.heading3.copyWith(
                          color: _result.startsWith('Lỗi') ? AppColors.error : AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.marginSmall),
                  Text(_result, style: AppTextStyles.body2),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCheckbox(String label, bool value, ValueChanged<bool?> onChanged) {
    return CheckboxListTile(
      title: Text(label, style: AppTextStyles.body1),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }
}
