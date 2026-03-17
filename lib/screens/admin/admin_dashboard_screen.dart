import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import '../../widgets/admin/admin_missions_section.dart';
import '../../widgets/admin/admin_levels_section.dart';
import '../../widgets/admin/admin_lessons_section.dart';
import '../../widgets/admin/admin_classes_section.dart';
import '../../widgets/admin/admin_users_section.dart';
import '../../widgets/admin/admin_seed_data_section.dart';

/// Màn hình Dashboard dành cho Admin - Giao diện bảng web
/// Chỉ admin mới có thể truy cập
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.user;

      if (currentUser == null || !currentUser.isAdmin) {
        Navigator.of(context).pushReplacementNamed('/');
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
              const Icon(Icons.computer, size: 64, color: AppColors.textSecondary),
              const SizedBox(height: AppDimensions.marginMedium),
              const Text(
                'Trang quản trị chỉ khả dụng trên Web',
                style: AppTextStyles.heading2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.marginSmall),
              Text(
                'Vui lòng truy cập từ trình duyệt web',
                style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    final authProvider = context.watch<AuthProvider>();
    final currentUser = authProvider.user;

    // Kiểm tra quyền admin
    if (currentUser == null || !currentUser.isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.primaryBackground,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 64, color: AppColors.textSecondary),
              const SizedBox(height: AppDimensions.marginMedium),
              const Text('Bạn không có quyền truy cập', style: AppTextStyles.heading2),
              const SizedBox(height: AppDimensions.marginSmall),
              Text(
                'Chỉ quản trị viên mới có thể truy cập trang này',
                style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
            decoration: const BoxDecoration(
              color: AppColors.cardBackground,
              border: Border(bottom: BorderSide(color: AppColors.borderLight, width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.admin_panel_settings, color: AppColors.warning, size: 32),
                    const SizedBox(width: AppDimensions.marginMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Quản trị hệ thống', style: AppTextStyles.heading1),
                          const SizedBox(height: 4),
                          Text(
                            'Xin chào, ${currentUser.displayName}',
                            style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.marginMedium),
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  isScrollable: true,
                  tabs: const [
                    Tab(icon: Icon(Icons.people), text: 'Người dùng'),
                    Tab(icon: Icon(Icons.library_books), text: 'Bộ thẻ'),
                    Tab(icon: Icon(Icons.class_), text: 'Lớp học'),
                    Tab(icon: Icon(Icons.flag), text: 'Nhiệm vụ'),
                    Tab(icon: Icon(Icons.military_tech), text: 'Level'),
                    Tab(icon: Icon(Icons.data_array), text: 'Seed Data'),
                  ],
                ),
              ],
            ),
          ),
          // Tab Views with keep alive
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                AdminUsersSection(),
                AdminLessonsSection(),
                AdminClassesSection(),
                AdminMissionsSection(),
                AdminLevelsSection(),
                AdminSeedDataSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
