import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/user_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/confirmation_dialog.dart';
import 'package:microquest/widgets/cards/user_card.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Widget hiển thị tab danh sách thành viên trong lớp
class MembersTab extends StatefulWidget {
  final ClassModel classModel;
  final VoidCallback? onRefresh;

  const MembersTab({
    super.key,
    required this.classModel,
    this.onRefresh,
  });

  @override
  State<MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<MembersTab> {
  late Future<List<UserModel>> _membersFuture;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  void _loadMembers() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    _membersFuture = userProvider.getUsersByIds(widget.classModel.memberIds);
  }

  /// Show confirmation dialog to remove member
  void _showRemoveConfirmation(BuildContext context, UserModel student) {
    ConfirmationDialog.show(
      context: context,
      title: 'Xóa học sinh khỏi lớp',
      message: 'Bạn có chắc chắn muốn xóa ${student.displayName} khỏi lớp?',
      confirmText: 'Xóa',
      cancelText: 'Hủy',
      confirmColor: AppColors.error,
      icon: Icons.person_remove,
      onConfirm: () => _removeMember(context, student.uid),
    );
  }

  /// Remove member from class
  Future<void> _removeMember(BuildContext context, String memberId) async {
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    
    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đang xóa học sinh...')),
    );

    final success = await classProvider.removeMemberFromClass(
      widget.classModel.id,
      memberId,
    );

    if (!mounted) return;

    if (success) {
      // Refresh members list
      _loadMembers();
      setState(() {});

      // Refresh parent if callback provided
      if (widget.onRefresh != null) {
        widget.onRefresh!();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa học sinh khỏi lớp'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(classProvider.errorMessage ?? 'Lỗi khi xóa học sinh'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Check if user is logged in
        if (authProvider.user == null) {
          return const EmptyStateView(
            icon: Icons.people,
            message: 'Bạn cần đăng nhập để xem danh sách thành viên',
          );
        }

        // Check if current user is teacher
        final isTeacher = authProvider.user!.uid == widget.classModel.teacherId;

        return FutureBuilder<List<UserModel>>(
          future: _membersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingIndicator();
            }

            final members = snapshot.data ?? [];

            // Separate teacher and students
            final teacher = members.firstWhere(
              (user) => user.uid == widget.classModel.teacherId,
              orElse: () => UserModel(
                uid: widget.classModel.teacherId,
                displayName: widget.classModel.teacherName,
                email: '',
                avatarUrl: null,
                level: 1,
                xp: 0,
                streak: 0,
                longestStreak: 0,
                lastActiveDate: DateTime.now(),
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
                achievements: {},
              ),
            );

            final students = members
                .where((user) => user.uid != widget.classModel.teacherId)
                .toList();

            // Sort students by name (alphabetically)
            students.sort((a, b) => a.displayName.compareTo(b.displayName));

            return RefreshIndicator(
              onRefresh: () async {
                if (widget.onRefresh != null) {
                  widget.onRefresh!();
                  // Wait a bit for the refresh to complete
                  await Future.delayed(const Duration(milliseconds: 500));
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppDimensions.spaceDialogLarge * 2),
                  children: [
                    // Teacher card
                    UserCard(
                      name: teacher.displayName,
                      role: 'Giáo viên',
                      avatar: teacher.displayName.substring(0, 1).toUpperCase(),
                      isTeacher: true,
                    ),
                    const SizedBox(height: AppDimensions.spaceDefault),
                    // Students section
                    if (students.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(AppDimensions.spaceLarge),
                        child: EmptyStateView(
                          icon: Icons.people_outline,
                          message: 'Chưa có học sinh nào trong lớp',
                        ),
                      )
                    else
                      ...students.map((student) {
                        return UserCard(
                          name: student.displayName,
                          role: 'Học sinh',
                          avatar:
                              student.displayName.substring(0, 1).toUpperCase(),
                          isTeacher: false,
                          onRemove: isTeacher
                              ? () => _showRemoveConfirmation(context, student)
                              : null,
                        );
                      }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

}
