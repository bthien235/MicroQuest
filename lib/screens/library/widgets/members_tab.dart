import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/cards/user_card.dart';
import 'package:microquest/core/constants/app_colors.dart';

/// Widget hiển thị tab danh sách thành viên trong lớp
///
/// Hiển thị:
/// - Teacher card (giáo viên)
/// - Loading message cho danh sách thành viên khác
/// - Empty state nếu chưa đăng nhập
class MembersTab extends StatelessWidget {
  final ClassModel classModel;

  const MembersTab({super.key, required this.classModel});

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

        // Show teacher card first
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 80),
            children: [
              // Teacher card
              UserCard(
                name: classModel.teacherName,
                role: 'Giáo viên',
                avatar: classModel.teacherName.substring(0, 1).toUpperCase(),
                isTeacher: true,
                progress: 100,
              ),
              // Loading indicator for other members
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Đang tải danh sách thành viên...',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
