import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart' show ImagePicker, ImageSource, XFile;
import '../../models/user_model.dart';
import '../../providers/user_provider.dart';
import '../../repositories/storage_repository.dart';
import '../../api/storage_api.dart';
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
  final _storageRepository = StorageRepository(StorageApi());
  final _imagePicker = ImagePicker();
  
  late TextEditingController _displayNameController;
  late TextEditingController _levelController;
  late TextEditingController _xpController;
  late TextEditingController _streakController;
  late TextEditingController _longestStreakController;

  bool _isLoading = false;
  File? _selectedImage;
  Uint8List? _selectedImageBytes;
  String? _currentAvatarUrl;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(text: widget.user.displayName);
    _levelController = TextEditingController(text: widget.user.level.toString());
    _xpController = TextEditingController(text: widget.user.xp.toString());
    _streakController = TextEditingController(text: widget.user.streak.toString());
    _longestStreakController = TextEditingController(text: widget.user.longestStreak.toString());
    _currentAvatarUrl = widget.user.avatarUrl;
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _levelController.dispose();
    _xpController.dispose();
    _streakController.dispose();
    _longestStreakController.dispose();
    super.dispose();
  }

  /// Kiểm tra file có phải ảnh hợp lệ không bằng magic bytes
  bool _isValidImage(Uint8List bytes) {
    if (bytes.length < 8) return false;
    
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return true;
    
    // PNG: 89 50 4E 47
    if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) return true;
    
    // GIF: 47 49 46 38
    if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x38) return true;
    
    // WebP: 52 49 46 46 ... 57 45 42 50
    if (bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
        bytes.length > 11 && bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50) {
      return true;
    }
    
    return false;
  }

  /// Lấy extension từ magic bytes
  String _getImageExtension(Uint8List bytes) {
    if (bytes.length < 8) return '.jpg';
    
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return '.jpg';
    if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) return '.png';
    if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x38) return '.gif';
    if (bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
        bytes.length > 11 && bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50) {
      return '.webp';
    }
    
    return '.jpg';
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          
          if (!_isValidImage(bytes)) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('File không phải ảnh hợp lệ. Vui lòng chọn file JPG hoặc PNG.'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
            return;
          }
          
          setState(() {
            _selectedImageBytes = bytes;
          });
        } else {
          setState(() {
            _selectedImage = File(image.path);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi chọn ảnh: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Widget _buildAvatarImage() {
    // Hiển thị ảnh đã chọn (mobile)
    if (_selectedImage != null && !kIsWeb) {
      return Image.file(_selectedImage!, fit: BoxFit.cover);
    }
    
    // Hiển thị ảnh đã chọn (web)
    if (_selectedImageBytes != null && kIsWeb) {
      return Image.memory(
        _selectedImageBytes!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    }
    
    // Hiển thị avatar hiện tại
    if (_currentAvatarUrl != null && _currentAvatarUrl!.isNotEmpty) {
      return Image.network(
        _currentAvatarUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    }
    
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.secondaryBackground,
      child: const Icon(Icons.person, size: 40, color: AppColors.textSecondary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.9).clamp(280.0, 500.0);

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxWidth: dialogWidth),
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
                  _buildHeader(),
                  const SizedBox(height: AppDimensions.marginLarge),

                  // Avatar Upload Section
                  _buildAvatarSection(),
                  const SizedBox(height: AppDimensions.marginMedium),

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

                  // Level
                  _buildTextField(
                    controller: _levelController,
                    label: 'Cấp độ',
                    icon: Icons.star,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Vui lòng nhập cấp độ';
                      final level = int.tryParse(value);
                      if (level == null || level < 1) return 'Cấp độ phải >= 1';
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
                      if (value == null || value.trim().isEmpty) return 'Vui lòng nhập XP';
                      final xp = int.tryParse(value);
                      if (xp == null || xp < 0) return 'XP phải >= 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppDimensions.marginMedium),

                  // Streak Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _streakController,
                          label: 'Streak hiện tại',
                          icon: Icons.local_fire_department,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return 'Vui lòng nhập streak';
                            final streak = int.tryParse(value);
                            if (streak == null || streak < 0) return 'Streak phải >= 0';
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
                            if (value == null || value.trim().isEmpty) return 'Vui lòng nhập streak';
                            final streak = int.tryParse(value);
                            if (streak == null || streak < 0) return 'Streak phải >= 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.marginLarge),

                  // Reset Password Section
                  _buildResetPasswordSection(),
                  const SizedBox(height: AppDimensions.marginLarge),

                  // Action Buttons
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingSmall),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          child: const Icon(Icons.edit, color: AppColors.primary, size: 24),
        ),
        const SizedBox(width: AppDimensions.marginMedium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chỉnh sửa thông tin',
                style: AppTextStyles.heading2.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppDimensions.spaceXSmall),
              Text(
                widget.user.email,
                style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary),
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
    );
  }

  Widget _buildAvatarSection() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          // Avatar Preview
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: ClipOval(child: _buildAvatarImage()),
            ),
          ),
          const SizedBox(width: AppDimensions.marginMedium),
          // Upload Buttons
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ảnh đại diện',
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceSmall),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.upload, size: AppDimensions.iconSmall),
                      label: const Text('Chọn ảnh'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textWhite,
                        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium, vertical: AppDimensions.paddingSmall),
                        textStyle: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceSmall),
                    if (_selectedImage != null || _selectedImageBytes != null || 
                        (_currentAvatarUrl != null && _currentAvatarUrl!.isNotEmpty))
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectedImage = null;
                            _selectedImageBytes = null;
                            _currentAvatarUrl = null;
                          });
                        },
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Xóa'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetPasswordSection() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_reset, color: AppColors.warning, size: 20),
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
                const SizedBox(height: AppDimensions.spaceXSmall),
                Text(
                  'Gửi email đặt lại mật khẩu cho user',
                  style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _isLoading ? null : _sendPasswordResetEmail,
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('Gửi email'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          child: const Text('Hủy'),
        ),
        const SizedBox(width: AppDimensions.marginSmall),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveChanges,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textWhite,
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
                  width: AppDimensions.iconMedium,
                  height: AppDimensions.iconMedium,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                  ),
                )
              : const Text('Lưu thay đổi'),
        ),
      ],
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
      style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.primary),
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
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        errorStyle: AppTextStyles.body3.copyWith(color: AppColors.error),
        filled: true,
        fillColor: AppColors.inputBackground,
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? newAvatarUrl = _currentAvatarUrl;
      final oldAvatarUrl = widget.user.avatarUrl;

      // Upload ảnh mới nếu có
      if (_selectedImage != null && !kIsWeb) {
        // Xóa ảnh cũ trước khi upload ảnh mới
        if (oldAvatarUrl != null && oldAvatarUrl.isNotEmpty) {
          await _storageRepository.deleteUserAvatar(oldAvatarUrl);
        }
        newAvatarUrl = await _storageRepository.uploadUserAvatar(widget.user.uid, _selectedImage!);
      } else if (_selectedImageBytes != null && kIsWeb) {
        // Xóa ảnh cũ trước khi upload ảnh mới
        if (oldAvatarUrl != null && oldAvatarUrl.isNotEmpty) {
          await _storageRepository.deleteUserAvatar(oldAvatarUrl);
        }
        String extension = _getImageExtension(_selectedImageBytes!);
        newAvatarUrl = await _storageRepository.uploadUserAvatarFromBytes(
          widget.user.uid,
          _selectedImageBytes!,
          'avatar$extension',
        );
      } else if (_currentAvatarUrl == null && oldAvatarUrl != null && oldAvatarUrl.isNotEmpty) {
        // User đã xóa avatar (click nút xóa)
        await _storageRepository.deleteUserAvatar(oldAvatarUrl);
        newAvatarUrl = null;
      }

      final userProvider = context.read<UserProvider>();

      await userProvider.updateUserInfo(
        uid: widget.user.uid,
        displayName: _displayNameController.text.trim(),
        avatarUrl: newAvatarUrl,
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
          SnackBar(content: Text('Lỗi: ${e.toString()}'), backgroundColor: AppColors.error),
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
            const Icon(Icons.email, color: AppColors.warning),
            const SizedBox(width: AppDimensions.marginSmall),
            Text(
              'Xác nhận',
              style: AppTextStyles.heading3.copyWith(color: AppColors.textPrimary),
            ),
          ],
        ),
        content: Text(
          'Gửi email đặt lại mật khẩu đến ${widget.user.email}?',
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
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
              foregroundColor: AppColors.textWhite,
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
          SnackBar(content: Text('Lỗi: ${e.toString()}'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
