import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/auth_provider.dart';

enum JoinResultType { success, warning, error }

class JoinResult {
  final JoinResultType type;
  final String message;
  final bool shouldRefresh;

  JoinResult({
    required this.type,
    required this.message,
    this.shouldRefresh = false,
  });
}

/// Dialog for joining class or lesson by share code
class JoinByCodeDialog extends StatefulWidget {
  const JoinByCodeDialog({super.key});

  @override
  State<JoinByCodeDialog> createState() => _JoinByCodeDialogState();
}

class _JoinByCodeDialogState extends State<JoinByCodeDialog> {
  final TextEditingController _codeController = TextEditingController();
  String _selectedType = 'class'; // 'class' or 'lesson'
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: const Text(
        'Tham gia bằng mã',
        style: TextStyle(color: AppColors.textPrimary),
      ),
      content: _isLoading
          ? const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chọn loại:',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppDimensions.spaceSmall),
                Row(
                  children: [
                    Expanded(
                      child: _buildTypeOption(
                        label: 'Lớp học',
                        icon: Icons.school,
                        isSelected: _selectedType == 'class',
                        onTap: () => setState(() => _selectedType = 'class'),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceSmall),
                    Expanded(
                      child: _buildTypeOption(
                        label: 'Bộ thẻ',
                        icon: Icons.style,
                        isSelected: _selectedType == 'lesson',
                        onTap: () => setState(() => _selectedType = 'lesson'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceDefault),
                TextField(
                  controller: _codeController,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    letterSpacing: 2,
                  ),
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'Nhập mã chia sẻ',
                    hintStyle: const TextStyle(color: AppColors.textHint),
                    filled: true,
                    fillColor: AppColors.secondaryBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(
                      _selectedType == 'class' ? Icons.school : Icons.style,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
      actions: _isLoading
          ? []
          : [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Hủy',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: _handleJoin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: const Text('Tham gia'),
              ),
            ],
    );
  }

  Widget _buildTypeOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: AppDimensions.iconLarge,
            ),
            const SizedBox(height: AppDimensions.spaceSmall),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleJoin() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      Navigator.pop(
        context,
        JoinResult(
          type: JoinResultType.error,
          message: 'Vui lòng nhập mã',
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.uid;

    if (userId == null) {
      Navigator.pop(
        context,
        JoinResult(
          type: JoinResultType.error,
          message: 'Vui lòng đăng nhập',
        ),
      );
      return;
    }

    // Show loading state
    setState(() {
      _isLoading = true;
    });

    // Perform join operation
    if (_selectedType == 'class') {
      await _joinClass(code, userId);
    } else {
      await _joinLesson(code, userId);
    }
  }

  Future<void> _joinClass(String code, String userId) async {
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    final result = await classProvider.joinClassByCode(code, userId);

    if (!mounted) return;

    // Prepare result
    JoinResult joinResult;
    if (result != null) {
      final errorMsg = classProvider.errorMessage ?? '';
      if (errorMsg == 'Bạn đã là thành viên của lớp này') {
        joinResult = JoinResult(
          type: JoinResultType.warning,
          message: errorMsg,
        );
      } else {
        joinResult = JoinResult(
          type: JoinResultType.success,
          message: 'Đã tham gia lớp "${result.name}"',
          shouldRefresh: true,
        );
      }
    } else {
      joinResult = JoinResult(
        type: JoinResultType.error,
        message: classProvider.errorMessage ?? 'Lỗi khi tham gia lớp',
      );
    }

    // Close dialog and return result
    if (mounted) {
      Navigator.pop(context, joinResult);
    }
  }

  Future<void> _joinLesson(String code, String userId) async {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final result = await lessonProvider.saveLessonByCode(code, userId);

    if (!mounted) return;

    // Prepare result
    JoinResult joinResult;
    if (result != null) {
      final errorMsg = lessonProvider.errorMessage ?? '';
      if (errorMsg == 'Bạn đã lưu bộ thẻ này rồi' ||
          errorMsg == 'Đây là bộ thẻ của bạn') {
        joinResult = JoinResult(
          type: JoinResultType.warning,
          message: errorMsg,
        );
      } else {
        joinResult = JoinResult(
          type: JoinResultType.success,
          message: 'Đã lưu bộ thẻ "${result.title}"',
          shouldRefresh: true,
        );
      }
    } else {
      joinResult = JoinResult(
        type: JoinResultType.error,
        message: lessonProvider.errorMessage ?? 'Lỗi khi lưu bộ thẻ',
      );
    }

    // Close dialog and return result
    if (mounted) {
      Navigator.pop(context, joinResult);
    }
  }
}
