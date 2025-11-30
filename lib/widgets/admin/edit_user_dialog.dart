import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';

/// Dialog chỉnh sửa thông tin user (Admin only)
class EditUserDialog extends StatefulWidget {
  final UserModel user;

  const EditUserDialog({
    super.key,
    required this.user,
  });

  @override
  State<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<EditUserDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _displayNameController;
  late TextEditingController _avatarUrlController;
  late TextEditingController _levelController;
  late TextEditingController _xpController;
  late TextEditingController _streakController;
  late TextEditingController _longestStreakController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(text: widget.user.displayName);
    _avatarUrlController = TextEditingController(text: widget.user.avatarUrl ?? '');
    _levelController = TextEditingController(text: widget.user.level.toString());
    _xpController = TextEditingController(text: widget.user.xp.toString());
    _streakController = TextEditingController(text: widget.user.streak.toString());
    _longestStreakController = TextEditingController(text: widget.user.longestStreak.toString());
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _avatarUrlController.dispose();
    _levelController.dispose();
    _xpController.dispose();
    _streakController.dispose();
    _longestStreakController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppDimensions.paddingSmall),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                        ),
                        child: Icon(
                          Icons.edit,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.marginMedium),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chỉnh sửa thông tin',
                              style: AppTextStyles.heading2.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.user.email,
                              style: AppTextStyles.body3.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.marginLarge),

                  // Display Name
                  _buildTextField(
                    controller: _displayNameController,
                    label: 'Tên hiển thị',
                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập tên hiển thị';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppDimensions.marginMedium),

                  // Avatar URL
                  _buildTextField(
                    controller: _avatarUrlController,
                    label: 'URL Avatar (tùy chọn)',
                    icon: Icons.image,
                  ),
                  const SizedBox(height: AppDimensions.marginMedium),

                  // Level
                  _buildTextField(
                    controller: _levelController,
                    label: 'Cấp độ',
                    icon: Icons.star,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập cấp độ';
                      }
                      final level = int.tryParse(value);
                      if (level == null || level < 1) {
                        return 'Cấp độ phải >= 1';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppDimensions.marginMedium),

                  // XP
                  _buildTextField(
                    controller: _xpController,
                    label: 'Tổng XP',
                    icon: Icons.emoji_events,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập XP';
                      }
                      final xp = int.tryParse(value);
                      if (xp == null || xp < 0) {
                        return 'XP phải >= 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppDimensions.marginMedium),

                  // Streak
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _streakController,
                          label: 'Streak hiện tại',
                          icon: Icons.local_fire_department,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Vui lòng nhập streak';
                            }
                            final streak = int.tryParse(value);
                            if (streak == null || streak < 0) {
                              return 'Streak phải >= 0';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: AppDimensions.marginMedium),
                      Expanded(
                        child: _buildTextField(
                          controller: _longestStreakController,
                          label: 'Streak dài nhất',
                          icon: Icons.military_tech,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Vui lòng nhập streak';
                            }
                            final streak = int.tryParse(value);
                            if (streak == null || streak < 0) {
                              return 'Streak phải >= 0';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.marginLarge),

                  // Reset Password Button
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
                        Icon(
                          Icons.lock_reset,
                          color: AppColors.warning,
                          size: 20,
                        ),
                        const SizedBox(width: AppDimensions.marginSmall),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Đặt lại mật khẩu',
                                style: AppTextStyles.body1.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Gửi email đặt lại mật khẩu cho user',
                                style: AppTextStyles.body3.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _isLoading ? null : _sendPasswordResetEmail,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.warning,
                          ),
                          child: const Text('Gửi email'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.marginLarge),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _isLoading ? null : () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                        ),
                        child: const Text('Hủy'),
                      ),
                      const SizedBox(width: AppDimensions.marginSmall),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _saveChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingLarge,
                            vertical: AppDimensions.paddingMedium,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                          ),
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
                            : const Text('Lưu thay đổi'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTextStyles.body1.copyWith(
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.body2.copyWith(
          color: AppColors.textSecondary,
        ),
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          borderSide: BorderSide(color: AppColors.error),
        ),
        errorStyle: AppTextStyles.body3.copyWith(
          color: AppColors.error,
        ),
        filled: true,
        fillColor: AppColors.inputBackground,
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userProvider = context.read<UserProvider>();

      await userProvider.updateUserInfo(
        uid: widget.user.uid,
        displayName: _displayNameController.text.trim(),
        avatarUrl: _avatarUrlController.text.trim().isEmpty 
            ? null 
            : _avatarUrlController.text.trim(),
        level: int.parse(_levelController.text),
        xp: int.parse(_xpController.text),
        streak: int.parse(_streakController.text),
        longestStreak: int.parse(_longestStreakController.text),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã cập nhật thông tin ${widget.user.displayName}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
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

  Future<void> _sendPasswordResetEmail() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        title: Row(
          children: [
            Icon(Icons.email, color: AppColors.warning),
            const SizedBox(width: AppDimensions.marginSmall),
            Text(
              'Xác nhận',
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: Text(
          'Gửi email đặt lại mật khẩu đến ${widget.user.email}?',
          style: AppTextStyles.body1.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.white,
            ),
            child: const Text('Gửi'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final userProvider = context.read<UserProvider>();
      await userProvider.sendPasswordResetEmail(widget.user.email);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã gửi email đặt lại mật khẩu đến ${widget.user.email}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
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
}
