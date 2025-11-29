import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/error_view.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/screens/library/widgets/class_header_card.dart';
import 'package:microquest/screens/library/widgets/class_tab_bar.dart';
import 'package:microquest/screens/library/widgets/study_sets_tab.dart';
import 'package:microquest/screens/library/widgets/members_tab.dart';
import 'package:microquest/screens/library/widgets/teacher_fab_menu.dart';
import 'package:microquest/screens/library/widgets/class_popup_menu.dart';

/// Màn hình hiển thị chi tiết lớp học
///
/// Entry point đơn giản, chỉ kiểm tra classModel và hiển thị ErrorView nếu không có
class ClassDetailsScreen extends StatefulWidget {
  final ClassModel? classModel;

  const ClassDetailsScreen({super.key, this.classModel});

  @override
  State<ClassDetailsScreen> createState() => _ClassDetailsScreenState();
}

class _ClassDetailsScreenState extends State<ClassDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    // If classModel provided, show content directly
    if (widget.classModel != null) {
      return ClassDetailsContent(classModel: widget.classModel!);
    }

    // Otherwise, get from route arguments
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is ClassModel) {
      return ClassDetailsContent(classModel: args);
    }

    // Error case - no classModel found
    return AppScaffold(
      title: 'Chi tiết lớp',
      body: ErrorView(
        message: 'Không tìm thấy thông tin lớp học',
        onRetry: () => Navigator.pop(context),
      ),
    );
  }
}

/// Widget chính hiển thị nội dung chi tiết lớp học
///
/// Sử dụng các extracted widgets và Provider methods
class ClassDetailsContent extends StatefulWidget {
  final ClassModel classModel;

  const ClassDetailsContent({super.key, required this.classModel});

  @override
  State<ClassDetailsContent> createState() => _ClassDetailsContentState();
}

class _ClassDetailsContentState extends State<ClassDetailsContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ClassModel _currentClassModel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _currentClassModel = widget.classModel;

    // Fetch lessons for this class
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fetchLessons();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Fetch lessons using Provider
  void _fetchLessons() {
    Provider.of<LessonProvider>(
      context,
      listen: false,
    ).fetchLessonsByIds(_currentClassModel.lessonIds);
  }

  /// Refresh class details using Provider
  Future<void> _refreshClassDetails() async {
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    await classProvider.fetchClassDetails(_currentClassModel.id);

    if (!mounted) return;

    // Check state and update if success
    if (classProvider.classDetailsState.isSuccess) {
      setState(() {
        _currentClassModel = classProvider.classDetailsState.data!;
      });
      _fetchLessons();
    }
  }

  /// Check if current user is teacher
  bool _isTeacher() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return _currentClassModel.teacherId == authProvider.user?.uid;
  }

  /// Handle share action using Provider
  Future<void> _handleShare() async {
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    final shareCode = await classProvider.shareClass(_currentClassModel.id);

    if (!mounted) return;

    if (shareCode != null) {
      // Share code retrieved successfully - popup menu will handle dialog
      // This is just for the AppBar share button
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã chia sẻ đã sẵn sàng'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(classProvider.errorMessage ?? 'Lỗi khi tạo mã chia sẻ'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Chi tiết lớp',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
          onPressed: _refreshClassDetails,
        ),
        if (_isTeacher())
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.textPrimary),
            onPressed: _handleShare,
          ),
        ClassPopupMenu(
          classModel: _currentClassModel,
          isTeacher: _isTeacher(),
          onRefresh: _refreshClassDetails,
        ),
      ],
      body: Column(
        children: [
          // Class Header Card
          ClassHeaderCard(classModel: _currentClassModel),
          const SizedBox(height: 16),
          // TabBar
          ClassTabBar(controller: _tabController),
          const SizedBox(height: 16),
          // TabBarView Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                StudySetsTab(
                  classModel: _currentClassModel,
                  isTeacher: _isTeacher(),
                  onRefresh: _refreshClassDetails,
                ),
                MembersTab(classModel: _currentClassModel),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _isTeacher()
          ? TeacherFabMenu(
              classModel: _currentClassModel,
              onRefresh: _refreshClassDetails,
            )
          : null,
    );
  }
}
