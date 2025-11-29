import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/widgets/common/confirmation_dialog.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget hiển thị popup menu cho class details
///
/// Menu items dựa trên role:
/// - Teacher: Chỉnh sửa, Chia sẻ, Xóa
/// - Student: Rời lớp
class ClassPopupMenu extends StatelessWidget {
  final ClassModel classModel;
  final bool isTeacher;
  final VoidCallback onRefresh;

  const ClassPopupMenu({
    super.key,
    required this.classModel,
    required this.isTeacher,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
      color: AppColors.cardBackground,
      onSelected: (value) {
        switch (value) {
          case 'edit':
            _handleEdit(context);
            break;
          case 'delete':
            _handleDelete(context);
            break;
          case 'share':
            _handleShare(context);
            break;
          case 'leave':
            _handleLeave(context);
            break;
        }
      },
      itemBuilder: (BuildContext context) {
        List<PopupMenuEntry<String>> items = [];

        if (isTeacher) {
          items.addAll([
            const PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: AppColors.textPrimary, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Chỉnh sửa',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'share',
              child: Row(
                children: [
                  Icon(Icons.share, color: AppColors.textPrimary, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Chia sẻ',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: AppColors.error, size: 20),
                  SizedBox(width: AppDimensions.paddingMedium),
                  Text('Xóa', style: TextStyle(color: AppColors.error)),
                ],
              ),
            ),
          ]);
        } else {
          items.add(
            const PopupMenuItem<String>(
              value: 'leave',
              child: Row(
                children: [
                  Icon(Icons.exit_to_app, color: AppColors.warning, size: 20),
                  SizedBox(width: AppDimensions.paddingMedium),
                  Text('Rời lớp', style: TextStyle(color: AppColors.warning)),
                ],
              ),
            ),
          );
        }

        return items;
      },
    );
  }

  Future<void> _handleEdit(BuildContext context) async {
    final result = await Navigator.pushNamed(
      context,
      RouteNames.createClass,
      arguments: classModel,
    );

    if (result != null && context.mounted) {
      onRefresh();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã cập nhật lớp học'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _handleDelete(BuildContext context) async {
    final classProvider = Provider.of<ClassProvider>(context, listen: false);

    ConfirmationDialog.show(
      context: context,
      title: 'Xóa lớp học',
      message:
          'Bạn có chắc chắn muốn xóa lớp "${classModel.name}"? Hành động này không thể hoàn tác.',
      confirmText: 'Xóa',
      cancelText: 'Hủy',
      confirmColor: AppColors.error,
      icon: Icons.delete,
      onConfirm: () async {
        final success = await classProvider.deleteClass(classModel.id);

        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đã xóa lớp học'),
                backgroundColor: AppColors.success,
                duration: Duration(seconds: 2),
              ),
            );
            Navigator.of(context).pop();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(classProvider.errorMessage ?? 'Lỗi khi xóa lớp'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      },
    );
  }

  Future<void> _handleShare(BuildContext context) async {
    final classProvider = Provider.of<ClassProvider>(context, listen: false);

    // Get share code using Provider method
    final shareCode = await classProvider.shareClass(classModel.id);

    if (shareCode != null && context.mounted) {
      _showShareDialog(context, shareCode, classProvider);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(classProvider.errorMessage ?? 'Lỗi khi tạo mã chia sẻ'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showShareDialog(
    BuildContext context,
    String code,
    ClassProvider classProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text(
          'Mã chia sẻ lớp học',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Chia sẻ mã này để học sinh có thể tham gia lớp học:',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    code,
                    style: AppTextStyles.heading2.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 2,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: AppColors.primary),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã sao chép mã'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Close current dialog
              Navigator.pop(context);

              // Generate new code
              final newCode = await classProvider.shareClass(classModel.id);

              if (newCode != null && context.mounted) {
                // Reopen dialog with new code
                _showShareDialog(context, newCode, classProvider);
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      classProvider.errorMessage ?? 'Lỗi khi tạo mã mới',
                    ),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: const Text(
              'Tạo mã mới',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Đóng',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLeave(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.uid;

    if (userId == null) return;

    ConfirmationDialog.show(
      context: context,
      title: 'Rời lớp học',
      message: 'Bạn có chắc chắn muốn rời khỏi lớp "${classModel.name}"?',
      confirmText: 'Rời lớp',
      cancelText: 'Hủy',
      confirmColor: AppColors.warning,
      icon: Icons.exit_to_app,
      onConfirm: () async {
        // TODO: Implement removeMemberFromClass in ClassProvider
        // For now, just show a message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Chức năng rời lớp đang được phát triển'),
              backgroundColor: AppColors.warning,
            ),
          );
        }
      },
    );
  }
}
