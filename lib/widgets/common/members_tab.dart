import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/models/user_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/widgets/common/empty_state_view.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/cards/user_card.dart';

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
                photoURL: '',
                totalXP: 0,
                level: 1,
                currentStreak: 0,
                longestStreak: 0,
                lastActiveDate: DateTime.now(),
                createdAt: DateTime.now(),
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 80),
                  children: [
                    // Teacher card
                    UserCard(
                      name: teacher.displayName,
                      role: 'Giáo viên',
                      avatar: teacher.displayName.substring(0, 1).toUpperCase(),
                      isTeacher: true,
                    ),
                    const SizedBox(height: 16),
                    // Students section
                    if (students.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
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
