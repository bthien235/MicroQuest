import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../core/constants/app_dimensions.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state_view.dart';
import 'admin_user_card.dart';

/// Widget hiển thị danh sách users cho admin
class AdminUsersList extends StatelessWidget {
  final List<UserModel> users;
  final bool isLoading;
  final VoidCallback onRefresh;

  const AdminUsersList({
    super.key,
    required this.users,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && users.isEmpty) {
      return const Center(
        child: LoadingIndicator(message: 'Đang tải danh sách người dùng...'),
      );
    }

    if (users.isEmpty) {
      return EmptyStateView(
        icon: Icons.people_outline,
        message: 'Chưa có người dùng',
        description: 'Hệ thống chưa có người dùng nào',
        actionLabel: 'Tải lại',
        onAction: onRefresh,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: users.length,
      separatorBuilder: (context, index) => const SizedBox(
        height: AppDimensions.marginSmall,
      ),
      itemBuilder: (context, index) {
        final user = users[index];
        return AdminUserCard(user: user);
      },
    );
  }
}
