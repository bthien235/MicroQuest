import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/widgets/common/confirmation_dialog.dart';
import 'package:microquest/widgets/dialogs/share_code_dialog.dart';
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
            PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  const Icon(Icons.edit, color: AppColors.textPrimary, size: AppDimensions.iconMedium),
                  const SizedBox(width: AppDimensions.spaceMedium),
                  Text(
                    'Chỉnh sửa',
                    style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'share',
              child: Row(
                children: [
                  const Icon(Icons.share, color: AppColors.textPrimary, size: AppDimensions.iconMedium),
                  const SizedBox(width: AppDimensions.spaceMedium),
                  Text(
                    'Chia sẻ',
                    style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(Icons.delete, color: AppColors.error, size: AppDimensions.iconMedium),
                  const SizedBox(width: AppDimensions.spaceMedium),
                  Text('Xóa', style: AppTextStyles.body2.copyWith(color: AppColors.error)),
                ],
              ),
            ),
          ]);
        } else {
          items.add(
            PopupMenuItem<String>(
              value: 'leave',
              child: Row(
                children: [
                  const Icon(Icons.exit_to_app, color: AppColors.warning, size: AppDimensions.iconMedium),
                  const SizedBox(width: AppDimensions.spaceMedium),
                  Text('Rời lớp', style: AppTextStyles.body2.copyWith(color: AppColors.warning)),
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
            // Navigate back with result to trigger refresh
            Navigator.of(context).pop(true);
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
      ShareCodeDialog.show(
        context: context,
        code: shareCode,
        title: 'Mã chia sẻ lớp học',
        description: 'Chia sẻ mã này để học sinh có thể tham gia lớp học:',
        onGenerateNewCode: () => classProvider.shareClass(classModel.id),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(classProvider.errorMessage ?? 'Lỗi khi tạo mã chia sẻ'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleLeave(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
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
        final success = await classProvider.removeMemberFromClass(
          classModel.id,
          userId,
        );

        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đã rời khỏi lớp học'),
                backgroundColor: AppColors.success,
                duration: Duration(seconds: 2),
              ),
            );
            // Navigate back with result to trigger refresh
            Navigator.of(context).pop(true);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  classProvider.errorMessage ?? 'Lỗi khi rời khỏi lớp',
                ),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      },
    );
  }
}
