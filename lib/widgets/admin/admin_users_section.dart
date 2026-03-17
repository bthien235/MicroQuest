import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../models/enums/user_role.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import 'admin_common_widgets.dart';
import 'edit_user_dialog.dart';
import 'user_details_dialog.dart';
import 'change_role_dialog.dart';

/// Admin section for managing users with keep alive support
class AdminUsersSection extends StatefulWidget {
  const AdminUsersSection({super.key});

  @override
  State<AdminUsersSection> createState() => _AdminUsersSectionState();
}

class _AdminUsersSectionState extends State<AdminUsersSection>
    with AutomaticKeepAliveClientMixin {
  String _searchQuery = '';
  UserRole? _filterRole;
  int _currentPage = 1;
  static const int _itemsPerPage = 10;
  bool _isInitialized = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isInitialized) {
        context.read<UserProvider>().getAllUsers();
        _isInitialized = true;
      }
    });
  }

  List<UserModel> _getFilteredUsers(List<UserModel> users) {
    var filtered = users;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((user) {
        return user.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    if (_filterRole != null) {
      filtered = filtered.where((user) => user.role == _filterRole).toList();
    }

    return filtered;
  }

  List<UserModel> _getPaginatedUsers(List<UserModel> users) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(0, users.length);
    return users.sublist(startIndex, endIndex);
  }

  int _getTotalPages(int totalItems) {
    return (totalItems / _itemsPerPage).ceil().clamp(1, double.infinity).toInt();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final userProvider = context.watch<UserProvider>();
    final filteredUsers = _getFilteredUsers(userProvider.allUsers);
    final totalPages = _getTotalPages(filteredUsers.length);
    final paginatedUsers = _getPaginatedUsers(filteredUsers);

    if (_currentPage > totalPages && totalPages > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _currentPage = totalPages);
      });
    }

    return Column(
      children: [
        AdminSectionHeader(
          icon: Icons.people,
          iconColor: AppColors.primary,
          title: 'Quản lý người dùng',
          subtitle: 'Quản lý tất cả người dùng trong hệ thống',
          stats: [
            AdminStatChip(
              icon: Icons.people,
              label: 'Tổng',
              value: userProvider.allUsers.length.toString(),
              color: AppColors.primary,
            ),
            AdminStatChip(
              icon: Icons.admin_panel_settings,
              label: 'Admin',
              value: userProvider.allUsers.where((u) => u.isAdmin).length.toString(),
              color: AppColors.error,
            ),
            AdminStatChip(
              icon: Icons.person,
              label: 'User',
              value: userProvider.allUsers.where((u) => u.isUser).length.toString(),
              color: AppColors.success,
            ),
          ],
          actions: [
            AdminSearchBar(
              hintText: 'Tìm kiếm theo tên hoặc email...',
              onChanged: (value) => setState(() {
                _searchQuery = value;
                _currentPage = 1;
              }),
            ),
            _buildRoleFilter(),
            IconButton(
              onPressed: () => userProvider.getAllUsers(),
              icon: const Icon(Icons.refresh),
              color: AppColors.primary,
              tooltip: 'Tải lại',
            ),
          ],
        ),
        Expanded(
          child: userProvider.isLoading && userProvider.allUsers.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : filteredUsers.isEmpty
                  ? const AdminEmptyState(
                      icon: Icons.people_outline,
                      title: 'Không tìm thấy người dùng',
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildUserTable(paginatedUsers),
                      ),
                    ),
        ),
        if (filteredUsers.isNotEmpty)
          AdminPagination(
            currentPage: _currentPage,
            totalPages: totalPages,
            totalItems: filteredUsers.length,
            itemsPerPage: _itemsPerPage,
            onPageChanged: (page) => setState(() => _currentPage = page),
          ),
      ],
    );
  }

  Widget _buildRoleFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: DropdownButton<UserRole?>(
        value: _filterRole,
        hint: const Text('Lọc theo vai trò'),
        dropdownColor: AppColors.cardBackground,
        underline: const SizedBox(),
        style: AppTextStyles.body1,
        items: [
          const DropdownMenuItem(value: null, child: Text('Tất cả')),
          DropdownMenuItem(
            value: UserRole.admin,
            child: Row(
              children: [
                const Icon(Icons.admin_panel_settings, size: AppDimensions.iconSmall, color: AppColors.error),
                const SizedBox(width: AppDimensions.spaceSmall),
                Text(UserRole.admin.displayName),
              ],
            ),
          ),
          DropdownMenuItem(
            value: UserRole.user,
            child: Row(
              children: [
                const Icon(Icons.person, size: AppDimensions.iconSmall, color: AppColors.success),
                const SizedBox(width: AppDimensions.spaceSmall),
                Text(UserRole.user.displayName),
              ],
            ),
          ),
        ],
        onChanged: (value) => setState(() {
          _filterRole = value;
          _currentPage = 1;
        }),
      ),
    );
  }

  Widget _buildUserTable(List<UserModel> users) {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    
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
          0: FlexColumnWidth(0.5),
          1: FlexColumnWidth(2),
          2: FlexColumnWidth(2.5),
          3: FlexColumnWidth(1),
          4: FlexColumnWidth(1),
          5: FlexColumnWidth(1),
          6: FlexColumnWidth(1.5),
          7: FlexColumnWidth(1),
        },
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.borderLight, width: 1),
        ),
        children: [
          const TableRow(
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusMedium),
                topRight: Radius.circular(AppDimensions.radiusMedium),
              ),
            ),
            children: [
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
          ...users.asMap().entries.map((entry) {
            return _buildTableRow(startIndex + entry.key + 1, entry.value);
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
        AdminTableCell(
          text: user.streak.toString(),
          icon: Icons.local_fire_department,
          iconColor: AppColors.streakOrange,
        ),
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
            vertical: AppDimensions.paddingXSmall,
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
                size: AppDimensions.iconSmall - 2,
                color: role.isAdmin ? AppColors.error : AppColors.success,
              ),
              const SizedBox(width: AppDimensions.spaceXSmall),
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
              icon: const Icon(Icons.info_outline, size: AppDimensions.iconSmall + 2),
              color: AppColors.primary,
              tooltip: 'Chi tiết',
              padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: AppDimensions.spaceXSmall),
            IconButton(
              onPressed: () => _showEditUserDialog(user),
              icon: const Icon(Icons.edit, size: AppDimensions.iconSmall + 2),
              color: AppColors.success,
              tooltip: 'Chỉnh sửa',
              padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: AppDimensions.spaceXSmall),
            IconButton(
              onPressed: () => _showChangeRoleDialog(user),
              icon: const Icon(Icons.admin_panel_settings, size: AppDimensions.iconSmall + 2),
              color: AppColors.warning,
              tooltip: 'Vai trò',
              padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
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
