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
import '../../widgets/admin/user_details_dialog.dart';
import '../../widgets/admin/change_role_dialog.dart';
import '../../widgets/admin/admin_common_widgets.dart';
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
                  AdminStatChip(
                    icon: Icons.people,
                    label: 'Tổng',
                    value: userProvider.allUsers.length.toString(),
                    color: AppColors.primary,
                  ),
                  AdminStatChip(
                    icon: Icons.admin_panel_settings,
                    label: 'Admin',
                    value: userProvider.allUsers
                        .where((u) => u.isAdmin)
                        .length
                        .toString(),
                    color: AppColors.error,
                  ),
                  AdminStatChip(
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
            children: const [
              AdminTableHeader(text: '#'),
              AdminTableHeader(text: 'Tên'),
              AdminTableHeader(text: 'Email'),
              AdminTableHeader(text: 'Vai trò'),
              AdminTableHeader(text: 'XP'),
              AdminTableHeader(text: 'Streak'),
              AdminTableHeader(text: 'Ngày tham gia'),
              AdminTableHeader(text: 'Thao tác'),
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

  TableRow _buildTableRow(int index, UserModel user) {
    return TableRow(
      children: [
        AdminTableCell(text: index.toString()),
        AdminTableCell(text: user.displayName, icon: Icons.person),
        AdminTableCell(text: user.email),
        _buildRoleBadgeCell(user.role),
        AdminTableCell(text: user.xp.toString()),
        AdminTableCell(text: '${user.streak} 🔥'),
        AdminTableCell(text: DateFormat('dd/MM/yyyy').format(user.createdAt)),
        _buildActionCell(user),
      ],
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
      builder: (context) => UserDetailsDialog(user: user),
    );
  }

  void _showChangeRoleDialog(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => ChangeRoleDialog(user: user),
    );
  }
}
