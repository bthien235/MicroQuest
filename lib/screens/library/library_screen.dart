import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/class_provider.dart';
import 'package:microquest/providers/test_room_provider.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/error_view.dart';
import 'package:microquest/widgets/buttons/fab_menu.dart';
import 'package:microquest/widgets/dialogs/join_by_code_dialog.dart';
import 'package:microquest/widgets/learning/join_room_dialog.dart';
import 'package:microquest/providers/match_room_provider.dart';
import 'package:microquest/screens/learning/match_room_screen.dart';
import 'package:microquest/widgets/library/library_header.dart';
import 'package:microquest/widgets/library/library_filter_tabs.dart';
import 'package:microquest/widgets/library/library_content.dart';
import 'package:microquest/models/enums/library_filter.dart';
import 'package:microquest/models/enums/library_sort.dart';
import 'package:microquest/models/enums/library_content_filter.dart';
import 'package:microquest/screens/learning/test_room_screen.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  LibraryFilter _selectedFilter = LibraryFilter.all;
  LibrarySort? _selectedSort;
  final Set<LibraryContentFilter> _selectedContentFilters = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase().trim();
    });
  }

  void _fetchData() {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user != null) {
      final userId = authProvider.user!.uid;
      lessonProvider.fetchLessonsByCreator(userId);
      lessonProvider.fetchSavedLessons(userId);
      classProvider.fetchClassesByMember(userId);
      classProvider.fetchClassesByTeacher(userId);
    }
  }


  Future<void> _showJoinDialog() async {
    final result = await showDialog<JoinResult>(
      context: context,
      builder: (context) => const JoinByCodeDialog(),
    );

    if (result != null && mounted) {
      _handleJoinResult(result);
    }
  }

  void _handleJoinResult(JoinResult result) {
    // Show snackbar
    Color backgroundColor;
    switch (result.type) {
      case JoinResultType.success:
        backgroundColor = AppColors.success;
        break;
      case JoinResultType.error:
        backgroundColor = AppColors.error;
        break;
      case JoinResultType.warning:
        backgroundColor = AppColors.warning;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: backgroundColor,
      ),
    );

    // Switch to saved filter and refresh data if successful
    if (result.shouldRefresh) {
      setState(() {
        _selectedFilter = LibraryFilter.saved;
      });
      // Refresh data to update UI
      _fetchData();
    }
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sắp xếp theo',
                  style: AppTextStyles.heading3,
                ),
                if (_selectedSort != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedSort = null;
                      });
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Xóa',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceDefault),
            ...LibrarySort.values.map((sort) {
              final isSelected = _selectedSort == sort;
              return ListTile(
                leading: Icon(
                  sort.icon,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
                title: Text(
                  sort.displayName,
                  style: AppTextStyles.body1.copyWith(
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(
                        Icons.check,
                        color: AppColors.primary,
                      )
                    : null,
                onTap: () {
                  setState(() {
                    _selectedSort = sort;
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
            const SizedBox(height: AppDimensions.spaceDefault),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Consumer2<LessonProvider, ClassProvider>(
              builder: (context, lessonProvider, classProvider, child) {
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                final lessons = lessonProvider.getFilteredLessons(
                  _selectedFilter.name,
                  searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
                  sortBy: _selectedSort?.name,
                );
                final classes = classProvider.getFilteredClasses(
                  _selectedFilter.name,
                  authProvider.user?.uid,
                  searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
                  sortBy: _selectedSort?.name,
                );
                return LibraryHeader(
                  lessonCount: lessons.length,
                  classCount: classes.length,
                );
              },
            ),

            // Search bar
            _buildSearchBar(),

            const SizedBox(height: AppDimensions.spaceDefault),

            // Filter tabs
            LibraryFilterTabs(
              selectedFilter: _selectedFilter,
              onFilterChanged: (filter) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              selectedContentFilters: _selectedContentFilters,
              onContentFilterToggle: (contentFilter) {
                setState(() {
                  if (_selectedContentFilters.contains(contentFilter)) {
                    _selectedContentFilters.remove(contentFilter);
                  } else {
                    _selectedContentFilters.add(contentFilter);
                  }
                });
              },
            ),

            const SizedBox(height: AppDimensions.spaceDefault),

            // Content
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFabMenu(),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.circular(
                  AppDimensions.radiusSmall,
                ),
              ),
              child: TextField(
                controller: _searchController,
                style: AppTextStyles.body1,
                decoration: InputDecoration(
                  hintText: 'Tìm bộ thẻ, lớp học...',
                  hintStyle: AppTextStyles.body2,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textHint,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingMedium,
                    vertical: AppDimensions.paddingSmall,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceSmall),
          InkWell(
            onTap: _showSortOptions,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.circular(
                  AppDimensions.radiusSmall,
                ),
              ),
              child: Icon(
                Icons.tune,
                color: _selectedSort != null
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }



  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }

  Future<void> _showJoinRoomDialog() async {
    final result = await showDialog<JoinRoomResult>(
      context: context,
      builder: (context) => const JoinRoomDialog(),
    );

    if (result == null || !mounted) return;

    switch (result.roomType) {
      case RoomType.testRoom:
        await _handleJoinTestRoom(result.roomCode);
        break;
      case RoomType.matchRoom:
        await _handleJoinMatchRoom(result.roomCode);
        break;
    }
  }

  Future<void> _handleJoinTestRoom(String roomCode) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final testRoomProvider = Provider.of<TestRoomProvider>(context, listen: false);
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final user = authProvider.user;

    if (user == null) {
      _showSnackBar('Vui lòng đăng nhập để tham gia', AppColors.error);
      return;
    }

    _showSnackBar('Đang tham gia phòng...', AppColors.primary);

    try {
      await testRoomProvider.joinRoom(roomCode: roomCode, user: user);

      if (!mounted) return;

      final roomState = testRoomProvider.roomState;
      if (roomState.isError) {
        _showSnackBar(roomState.errorMessage ?? 'Không thể tham gia phòng', AppColors.error);
        return;
      }

      final room = roomState.data;
      if (room == null) {
        _showSnackBar('Không tìm thấy phòng', AppColors.error);
        return;
      }

      final cards = await lessonProvider.getCards(room.lessonId);
      if (!mounted) return;

      if (cards.isEmpty) {
        _showSnackBar('Không thể tải dữ liệu bài học', AppColors.error);
        testRoomProvider.leaveRoom();
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TestRoomScreen(
            cards: cards,
            isHost: false,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        _showSnackBar('Có lỗi xảy ra: ${e.toString()}', AppColors.error);
      }
    }
  }

  Future<void> _handleJoinMatchRoom(String roomCode) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final matchRoomProvider = Provider.of<MatchRoomProvider>(context, listen: false);
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final user = authProvider.user;

    if (user == null) {
      _showSnackBar('Vui lòng đăng nhập để tham gia', AppColors.error);
      return;
    }

    _showSnackBar('Đang tham gia phòng...', AppColors.info);

    try {
      await matchRoomProvider.joinRoom(
        roomCode: roomCode,
        user: user,
      );

      if (!mounted) return;

      final roomState = matchRoomProvider.roomState;
      if (roomState.isError) {
        _showSnackBar(
          roomState.errorMessage ?? 'Không thể tham gia phòng',
          AppColors.error,
        );
        return;
      }

      final room = roomState.data;
      if (room == null) {
        _showSnackBar('Không tìm thấy phòng', AppColors.error);
        return;
      }

      final cards = await lessonProvider.getCards(room.lessonId);
      if (!mounted) return;

      if (cards.isEmpty) {
        _showSnackBar('Không thể tải dữ liệu bài học', AppColors.error);
        matchRoomProvider.leaveRoom();
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MatchRoomScreen(
            cards: cards,
            isHost: false,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        _showSnackBar('Có lỗi xảy ra: ${e.toString()}', AppColors.error);
      }
    }
  }

  Widget _buildFabMenu() {
    return FabMenu(
      menuItems: [
        FabMenuItem(
          icon: Icons.meeting_room,
          label: 'Vào phòng',
          onPressed: _showJoinRoomDialog,
        ),
        FabMenuItem(
          icon: Icons.group_add,
          label: 'Tham gia',
          onPressed: _showJoinDialog,
        ),
        FabMenuItem(
          icon: Icons.school,
          label: 'Tạo lớp',
          onPressed: () => NavigationService.toCreateClass(),
        ),
        FabMenuItem(
          icon: Icons.style,
          label: 'Tạo bộ thẻ',
          onPressed: () => NavigationService.toCreateStudySet(),
        ),
      ],
    );
  }


  Widget _buildContent() {
    return Consumer2<LessonProvider, ClassProvider>(
      builder: (context, lessonProvider, classProvider, child) {
        if (lessonProvider.isLoading || classProvider.isLoading) {
          return const LoadingIndicator();
        }

        if (lessonProvider.errorMessage != null) {
          return ErrorView(
            message: lessonProvider.errorMessage!,
            onRetry: _fetchData,
          );
        }

        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final lessons = lessonProvider.getFilteredLessons(
          _selectedFilter.name,
          searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
          sortBy: _selectedSort?.name,
        );
        final classes = classProvider.getFilteredClasses(
          _selectedFilter.name,
          authProvider.user?.uid,
          searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
          sortBy: _selectedSort?.name,
        );

        return LibraryContent(
          lessons: lessons,
          classes: classes,
          selectedFilter: _selectedFilter,
          selectedContentFilters: _selectedContentFilters,
          onRefresh: _fetchData,
          onShowJoinDialog: _showJoinDialog,
        );
      },
    );
  }
}
