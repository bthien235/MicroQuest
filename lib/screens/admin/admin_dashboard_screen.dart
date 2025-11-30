import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../models/enums/user_role.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import '../../widgets/admin/admin_missions_section.dart';
import '../../widgets/admin/admin_levels_section.dart';
import '../../widgets/admin/admin_lessons_section.dart';
import '../../widgets/admin/admin_classes_section.dart';
import '../../widgets/admin/edit_user_dialog.dart';
import 'package:intl/intl.dart';

/// Màn hình Dashboard dành cho Admin - Giao diện bảng web
/// Chỉ admin mới có thể truy cập
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  UserRole? _filterRole;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    
    // Kiểm tra quyền và load danh sách users
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.user;

      // Nếu không phải admin, redirect về home
      if (currentUser == null || !currentUser.isAdmin) {
        Navigator.of(context).pushReplacementNamed('/');
        return;
      }

      // Load danh sách users nếu là admin
      context.read<UserProvider>().getAllUsers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<UserModel> _getFilteredUsers(List<UserModel> users) {
    var filtered = users;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((user) {
        return user.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Filter by role
    if (_filterRole != null) {
      filtered = filtered.where((user) => user.role == _filterRole).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    // Chỉ cho phép truy cập trên web
    if (!kIsWeb) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.computer,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: AppDimensions.marginMedium),
              const Text(
                'Trang quản trị chỉ khả dụng trên Web',
                style: AppTextStyles.heading2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.marginSmall),
              Text(
                'Vui lòng truy cập từ trình duyệt web',
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final currentUser = authProvider.user;

    // Kiểm tra quyền admin
    if (currentUser == null || !currentUser.isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: AppDimensions.marginMedium),
              const Text(
                'Bạn không có quyền truy cập',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: AppDimensions.marginSmall),
              Text(
                'Chỉ quản trị viên mới có thể truy cập trang này',
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final filteredUsers = _getFilteredUsers(userProvider.allUsers);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            decoration: const BoxDecoration(
              color: AppColors.cardBackground,
              border: Border(
                bottom: BorderSide(color: AppColors.borderLight, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings,
                      color: AppColors.warning,
                      size: 32,
                    ),
                    const SizedBox(width: AppDimensions.marginMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quản trị hệ thống',
                            style: AppTextStyles.heading1,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Xin chào, ${currentUser.displayName}',
                            style: AppTextStyles.body2.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.marginMedium),
                // Tab Bar
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  isScrollable: true,
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.people),
                      text: 'Người dùng',
                    ),
                    Tab(
                      icon: Icon(Icons.library_books),
                      text: 'Bộ thẻ',
                    ),
                    Tab(
                      icon: Icon(Icons.class_),
                      text: 'Lớp học',
                    ),
                    Tab(
                      icon: Icon(Icons.flag),
                      text: 'Nhiệm vụ',
                    ),
                    Tab(
                      icon: Icon(Icons.military_tech),
                      text: 'Level',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Users Tab
                _buildUsersTab(filteredUsers, userProvider),
                // Lessons Tab
                const AdminLessonsSection(),
                // Classes Tab
                const AdminClassesSection(),
                // Missions Tab
                const AdminMissionsSection(),
                // Levels Tab
                const Padding(
                  padding: EdgeInsets.all(AppDimensions.paddingLarge),
                  child: AdminLevelsSection(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab(List<UserModel> filteredUsers, UserProvider userProvider) {
    return Column(
      children: [
        // Search and Filter Bar
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          decoration: const BoxDecoration(
            color: AppColors.cardBackground,
            border: Border(
              bottom: BorderSide(color: AppColors.borderLight, width: 1),
            ),
          ),
          child: Column(
            children: [
              // Stats
              Wrap(
                spacing: AppDimensions.marginSmall,
                runSpacing: AppDimensions.marginSmall,
                children: [
                  _buildStatChip(
                    icon: Icons.people,
                    label: 'Tổng',
                    value: userProvider.allUsers.length.toString(),
                    color: AppColors.primary,
                  ),
                  _buildStatChip(
                    icon: Icons.admin_panel_settings,
                    label: 'Admin',
                    value: userProvider.allUsers
                        .where((u) => u.isAdmin)
                        .length
                        .toString(),
                    color: AppColors.error,
                  ),
                  _buildStatChip(
                    icon: Icons.person,
                    label: 'User',
                    value: userProvider.allUsers
                        .where((u) => u.isUser)
                        .length
                        .toString(),
                    color: AppColors.success,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.marginMedium),
              // Search and Filter
              Wrap(
                spacing: AppDimensions.marginMedium,
                runSpacing: AppDimensions.marginSmall,
                children: [
                  SizedBox(
                    width: 400,
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      style: AppTextStyles.body1,
                      decoration: InputDecoration(
                        hintText: 'Tìm kiếm theo tên hoặc email...',
                        hintStyle: AppTextStyles.body2.copyWith(
                          color: AppColors.textHint,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.textSecondary,
                        ),
                        filled: true,
                        fillColor: AppColors.inputBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMedium,
                          ),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.paddingMedium,
                          vertical: AppDimensions.paddingSmall,
                        ),
                      ),
                    ),
                  ),
                  // Filter by role
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingMedium,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inputBackground,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusMedium,
                      ),
                    ),
                    child: DropdownButton<UserRole?>(
                      value: _filterRole,
                      hint: const Text('Lọc theo vai trò'),
                      dropdownColor: AppColors.cardBackground,
                      underline: const SizedBox(),
                      style: AppTextStyles.body1,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Tất cả'),
                        ),
                        DropdownMenuItem(
                          value: UserRole.admin,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.admin_panel_settings,
                                size: 16,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: 8),
                              Text(UserRole.admin.displayName),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.user,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.person,
                                size: 16,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 8),
                              Text(UserRole.user.displayName),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _filterRole = value;
                        });
                      },
                    ),
                  ),
                  // Refresh button
                  IconButton(
                    onPressed: () => userProvider.getAllUsers(),
                    icon: const Icon(Icons.refresh),
                    color: AppColors.primary,
                    tooltip: 'Tải lại',
                  ),
                ],
              ),
            ],
          ),
        ),
        // Table
        Expanded(
          child: userProvider.isLoading && userProvider.allUsers.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )
              : filteredUsers.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 64,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: AppDimensions.marginMedium),
                          Text(
                            'Không tìm thấy người dùng',
                            style: AppTextStyles.heading2,
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildUserTable(filteredUsers),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTextStyles.heading3.copyWith(color: color),
              ),
              Text(
                label,
                style: AppTextStyles.body3.copyWith(color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserTable(List<UserModel> users) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.paddingLarge),
      constraints: const BoxConstraints(minWidth: 1200),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(0.5), // #
          1: FlexColumnWidth(2), // Tên
          2: FlexColumnWidth(2.5), // Email
          3: FlexColumnWidth(1), // Vai trò
          4: FlexColumnWidth(1), // XP
          5: FlexColumnWidth(1), // Streak
          6: FlexColumnWidth(1.5), // Ngày tham gia
          7: FlexColumnWidth(1), // Thao tác
        },
        border: TableBorder(
          horizontalInside: BorderSide(color: AppColors.borderLight, width: 1),
        ),
        children: [
          // Header
          TableRow(
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            children: [
              _buildTableHeader('#'),
              _buildTableHeader('Tên'),
              _buildTableHeader('Email'),
              _buildTableHeader('Vai trò'),
              _buildTableHeader('XP'),
              _buildTableHeader('Streak'),
              _buildTableHeader('Ngày tham gia'),
              _buildTableHeader('Thao tác'),
            ],
          ),
          // Rows
          ...users.asMap().entries.map((entry) {
            final index = entry.key;
            final user = entry.value;
            return _buildTableRow(index + 1, user);
          }),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Text(
        text,
        style: AppTextStyles.label.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  TableRow _buildTableRow(int index, UserModel user) {
    return TableRow(
      children: [
        _buildTableCell(index.toString()),
        _buildTableCell(
          user.displayName,
          icon: Icons.person,
        ),
        _buildTableCell(user.email),
        _buildRoleBadgeCell(user.role),
        _buildTableCell(user.xp.toString()),
        _buildTableCell('${user.streak} 🔥'),
        _buildTableCell(
          DateFormat('dd/MM/yyyy').format(user.createdAt),
        ),
        _buildActionCell(user),
      ],
    );
  }

  Widget _buildTableCell(String text, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.body2,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleBadgeCell(UserRole role) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingSmall,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: role.isAdmin
                ? AppColors.error.withValues(alpha: 0.1)
                : AppColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                role.isAdmin ? Icons.admin_panel_settings : Icons.person,
                size: 14,
                color: role.isAdmin ? AppColors.error : AppColors.success,
              ),
              const SizedBox(width: 4),
              Text(
                role.displayName,
                style: AppTextStyles.body3.copyWith(
                  color: role.isAdmin ? AppColors.error : AppColors.success,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCell(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      child: FittedBox(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _showUserDetails(user),
              icon: const Icon(Icons.info_outline, size: 18),
              color: AppColors.primary,
              tooltip: 'Chi tiết',
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: () => _showEditUserDialog(user),
              icon: const Icon(Icons.edit, size: 18),
              color: AppColors.success,
              tooltip: 'Chỉnh sửa',
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: () => _showChangeRoleDialog(user),
              icon: const Icon(Icons.admin_panel_settings, size: 18),
              color: AppColors.warning,
              tooltip: 'Vai trò',
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditUserDialog(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => EditUserDialog(user: user),
    );
  }

  void _showUserDetails(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        title: Text(
          'Thông tin ${user.displayName}',
          style: AppTextStyles.heading2.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('UID', user.uid),
              _buildDetailRow('Email', user.email),
              _buildDetailRow('Vai trò', user.role.displayName),
              _buildDetailRow('Tổng XP', user.xp.toString()),
              _buildDetailRow('Streak hiện tại', '${user.streak} ngày'),
              _buildDetailRow('Streak dài nhất', '${user.longestStreak} ngày'),
              _buildDetailRow(
                'Tham gia',
                DateFormat('dd/MM/yyyy HH:mm').format(user.createdAt),
              ),
              _buildDetailRow(
                'Hoạt động gần nhất',
                DateFormat('dd/MM/yyyy HH:mm').format(user.lastActiveDate),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
            ),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.marginSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label:',
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body1.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangeRoleDialog(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        title: Text(
          'Thay đổi vai trò',
          style: AppTextStyles.heading2.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chọn vai trò mới cho ${user.displayName}:',
              style: AppTextStyles.body1.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            ListTile(
              leading: const Icon(Icons.person, color: AppColors.success),
              title: Text(
                'Người dùng',
                style: AppTextStyles.body1.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: user.isUser
                  ? const Icon(Icons.check, color: AppColors.success)
                  : null,
              onTap: () {
                if (!user.isUser) {
                  _changeRole(user, UserRole.user);
                }
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.admin_panel_settings,
                color: AppColors.error,
              ),
              title: Text(
                'Quản trị viên',
                style: AppTextStyles.body1.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: user.isAdmin
                  ? const Icon(Icons.check, color: AppColors.success)
                  : null,
              onTap: () {
                if (!user.isAdmin) {
                  _changeRole(user, UserRole.admin);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }

  void _changeRole(UserModel user, UserRole newRole) {
    final userProvider = context.read<UserProvider>();

    Navigator.pop(context); // Đóng dialog

    userProvider.updateUserRole(user.uid, newRole).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã thay đổi vai trò của ${user.displayName} thành ${newRole.displayName}',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${error.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    });
  }
}
