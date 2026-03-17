import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';

/// Dialog for selecting users to add to a class or lesson
/// Supports multi-select with search functionality
class UserSelectionDialog extends StatefulWidget {
  final List<String> selectedUserIds;
  final String title;
  final String? excludeUserId; // User to exclude (e.g., teacher)

  const UserSelectionDialog({
    super.key,
    required this.selectedUserIds,
    this.title = 'Chọn người dùng',
    this.excludeUserId,
  });

  @override
  State<UserSelectionDialog> createState() => _UserSelectionDialogState();
}

class _UserSelectionDialogState extends State<UserSelectionDialog> {
  late List<String> _selectedIds;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedIds = List.from(widget.selectedUserIds);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      if (userProvider.allUsers.isEmpty) {
        userProvider.getAllUsers();
      }
    });
  }

  List<UserModel> _getFilteredUsers(List<UserModel> users) {
    var filtered = users;

    // Exclude specific user if provided
    if (widget.excludeUserId != null) {
      filtered = filtered.where((u) => u.uid != widget.excludeUserId).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((user) {
        return user.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final filteredUsers = _getFilteredUsers(userProvider.allUsers);

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              children: [
                const Icon(Icons.people, color: AppColors.primary),
                const SizedBox(width: AppDimensions.marginSmall),
                Text(widget.title, style: AppTextStyles.heading2),
              ],
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            // Search bar
            TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              style: AppTextStyles.body1,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm theo tên hoặc email...',
                hintStyle: AppTextStyles.body2.copyWith(color: AppColors.textHint),
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.inputBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            // Selected count
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Đã chọn: ${_selectedIds.length} người dùng',
                  style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
                ),
                if (_selectedIds.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => _selectedIds.clear()),
                    child: const Text('Bỏ chọn tất cả'),
                  ),
              ],
            ),
            const Divider(),
            // User list
            Expanded(
              child: userProvider.isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : filteredUsers.isEmpty
                      ? const Center(
                          child: Text('Không tìm thấy người dùng', style: AppTextStyles.body1),
                        )
                      : ListView.builder(
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = filteredUsers[index];
                            final isSelected = _selectedIds.contains(user.uid);
                            return _buildUserTile(user, isSelected);
                          },
                        ),
            ),
            const SizedBox(height: AppDimensions.marginMedium),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                const SizedBox(width: AppDimensions.spaceSmall),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, _selectedIds),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                  ),
                  child: const Text('Xác nhận'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTile(UserModel user, bool isSelected) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isSelected ? AppColors.primary : AppColors.secondaryBackground,
        child: Text(
          user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?',
          style: TextStyle(
            color: isSelected ? AppColors.textWhite : AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(user.displayName, style: AppTextStyles.body1),
      subtitle: Text(user.email, style: AppTextStyles.body3.copyWith(color: AppColors.textSecondary)),
      trailing: Checkbox(
        value: isSelected,
        onChanged: (value) {
          setState(() {
            if (value == true) {
              _selectedIds.add(user.uid);
            } else {
              _selectedIds.remove(user.uid);
            }
          });
        },
        activeColor: AppColors.primary,
      ),
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedIds.remove(user.uid);
          } else {
            _selectedIds.add(user.uid);
          }
        });
      },
    );
  }
}
