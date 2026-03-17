import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/class_model.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/error_view.dart';
import 'package:microquest/widgets/dialogs/share_code_dialog.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/widgets/cards/class_header_card.dart';
import 'package:microquest/widgets/common/class_tab_bar.dart';
import 'package:microquest/widgets/common/study_sets_tab.dart';
import 'package:microquest/widgets/common/members_tab.dart';
import 'package:microquest/widgets/buttons/teacher_fab_menu.dart';
import 'package:microquest/widgets/common/class_popup_menu.dart';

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
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Fetch updated class details
    await classProvider.fetchClassDetails(_currentClassModel.id);

    if (!mounted) return;

    // Check state and update if success
    if (classProvider.classDetailsState.isSuccess) {
      setState(() {
        _currentClassModel = classProvider.classDetailsState.data!;
      });
      _fetchLessons();
      
      // Refresh class lists in LibraryScreen
      if (authProvider.user != null) {
        final userId = authProvider.user!.uid;
        classProvider.fetchClassesByMember(userId);
        classProvider.fetchClassesByTeacher(userId);
      }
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
      ShareCodeDialog.show(
        context: context,
        code: shareCode,
        title: 'Mã chia sẻ lớp học',
        description: 'Chia sẻ mã này để học sinh có thể tham gia lớp học:',
        onGenerateNewCode: () => classProvider.shareClass(_currentClassModel.id, forceNew: true),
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
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // Class Header Card - scrollable
            SliverToBoxAdapter(
              child: ClassHeaderCard(classModel: _currentClassModel),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            // TabBar - pinned at top when scrolled
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabBarDelegate(
                child: ClassTabBar(controller: _tabController),
                height: 48,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            StudySetsTab(
              key: ValueKey('studysets_${_currentClassModel.id}_${_currentClassModel.lessonIds.length}'),
              classModel: _currentClassModel,
              isTeacher: _isTeacher(),
              onRefresh: _refreshClassDetails,
            ),
            MembersTab(
              key: ValueKey('members_${_currentClassModel.id}_${_currentClassModel.memberIds.length}'),
              classModel: _currentClassModel,
              onRefresh: _refreshClassDetails,
            ),
          ],
        ),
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


/// Delegate để TabBar có thể pinned khi scroll
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _SliverTabBarDelegate({required this.child, this.height = 56});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(
      child: Container(
        color: AppColors.primaryBackground,
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return child != oldDelegate.child || height != oldDelegate.height;
  }
}
