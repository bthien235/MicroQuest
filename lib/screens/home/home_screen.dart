import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/widgets/buttons/primary_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final List<String> dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStreakData();
  }

  void _loadStreakData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userProvider = context.read<UserProvider>();
      final uid = authProvider.user?.uid;
      if (uid != null && uid.isNotEmpty) {
        userProvider.fetchWeeklyStreakData(uid);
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
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = authProvider.user;
    final streakDays = userProvider.weeklyStreakData;
    return Container(
      color: AppColors.primaryBackground,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.home, color: Colors.white, size: 28),
                        SizedBox(width: 12),
                        Text(
                          'Trang chủ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E2749),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${user?.xp ?? 0} XP',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Greeting
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Xin chào!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(context, RouteNames.mission);
                      },
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSmall,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.purple.shade600,
                              Colors.purple.shade400,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusSmall,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.purple.withValues(alpha: 0.4),
                              blurRadius: 8,
                              spreadRadius: 0,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.stars_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Nhiệm vụ',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Streak Section với hiệu ứng lửa đẹp
              Builder(
                builder: (context) {
                  // Kiểm tra hôm nay đã thắp chuỗi chưa
                  final todayIndex = DateTime.now().weekday - 1; // 0 = T2, 6 = CN
                  final hasBurnedToday = streakDays.isNotEmpty && 
                      todayIndex >= 0 && 
                      todayIndex < streakDays.length && 
                      streakDays[todayIndex];
                  
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                        border: Border.all(color: AppColors.borderLight, width: 1),
                      ),
                      child: Column(
                        children: [
                          // Header với lửa và số streak tách riêng
                          Row(
                            children: [
                              // Icon lửa với hiệu ứng glow (chỉ sáng khi đã thắp hôm nay)
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: hasBurnedToday
                                      ? RadialGradient(
                                          colors: [
                                            Colors.orange.withValues(alpha: 0.3),
                                            Colors.transparent,
                                          ],
                                          radius: 0.8,
                                        )
                                      : null,
                                  color: hasBurnedToday ? null : const Color(0xFF2D3748),
                                  boxShadow: hasBurnedToday
                                      ? [
                                          BoxShadow(
                                            color: Colors.orange.withValues(alpha: 0.4),
                                            blurRadius: 16,
                                            spreadRadius: 2,
                                          ),
                                          BoxShadow(
                                            color: Colors.red.withValues(alpha: 0.2),
                                            blurRadius: 24,
                                            spreadRadius: 4,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: hasBurnedToday
                                    ? ShaderMask(
                                        shaderCallback: (bounds) => const LinearGradient(
                                          colors: [
                                            Color(0xFFFF6B35),
                                            Color(0xFFFF8C42),
                                            Color(0xFFFFD93D),
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          stops: [0.0, 0.5, 1.0],
                                        ).createShader(bounds),
                                        child: const Icon(
                                          Icons.local_fire_department,
                                          size: 44,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        Icons.local_fire_department,
                                        size: 44,
                                        color: Colors.grey.shade600,
                                      ),
                              ),
                          const SizedBox(width: 16),
                          // Số streak và thông tin
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      '${user?.streak ?? 0}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        height: 1,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'ngày streak',
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),

                              ],
                            ),
                          ),
                          // Nút xem lịch streak
                          InkWell(
                            onTap: () => _showStreakCalendarDialog(context, userProvider),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.visibility_outlined,
                                color: Colors.grey.shade500,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Các ngày trong tuần với icon lửa
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(7, (index) {
                          final isActive = streakDays[index];
                          return Column(
                            children: [
                              // Ô ngày với icon lửa khi active
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isActive
                                      ? null
                                      : const Color(0xFF2D3748),
                                  gradient: isActive
                                      ? const RadialGradient(
                                          colors: [
                                            Color(0xFFFF8C42),
                                            Color(0xFFFF6B35),
                                          ],
                                          radius: 0.85,
                                        )
                                      : null,
                                  boxShadow: isActive
                                      ? [
                                          BoxShadow(
                                            color: Colors.orange.withValues(alpha: 0.5),
                                            blurRadius: 10,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: isActive
                                    ? ShaderMask(
                                        shaderCallback: (bounds) =>
                                            const LinearGradient(
                                          colors: [
                                            Color(0xFFFFD93D),
                                            Colors.white,
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ).createShader(bounds),
                                        child: const Icon(
                                          Icons.local_fire_department,
                                          size: 22,
                                          color: Colors.white,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                dayLabels[index],
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.orange.shade300
                                      : Colors.grey.shade600,
                                  fontSize: 11,
                                  fontWeight: isActive
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Current Lesson Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                    border: Border.all(color: AppColors.borderLight, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Chủ đề: Từ vựng cơ bản',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Icon(Icons.book, color: Colors.white70, size: 16),
                          SizedBox(width: 6),
                          Text(
                            'Bài 3 • 14/20',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: const LinearProgressIndicator(
                          value: 0.7,
                          minHeight: 8,
                          backgroundColor: Color(0xFF2D3748),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.green,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              text: 'Tiếp tục',
                              icon: Icons.play_arrow,
                              backgroundColor: AppColors.success,
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Tính năng đang phát triển'),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.secondaryBackground,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusSmall,
                              ),
                            ),
                            child: IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.change_circle_outlined,
                                color: Colors.white,
                              ),
                              padding: const EdgeInsets.all(12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Learning Path Section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Bộ lộ trình',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Modern TabBar với gradient và icon
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: AppColors.borderLight, width: 1),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade600, Colors.blue.shade400],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withValues(alpha: 0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.grey.shade500,
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    tabs: const [
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, size: 16),
                            SizedBox(width: 6),
                            Text('Đã học'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_circle, size: 16),
                            SizedBox(width: 6),
                            Text('Đang học'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.map, size: 16),
                            SizedBox(width: 6),
                            Text('Lộ trình'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Scrollable Lesson Cards
              SizedBox(
                height: 280,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildLessonCard(
                      title: 'Bài 1: Chào hỏi',
                      subtitle: 'Hoàn thành • 100%',
                      progress: 1.0,
                      isLocked: false,
                      isCompleted: true,
                    ),
                    _buildLessonCard(
                      title: 'Bài 2: Giới thiệu bản thân',
                      subtitle: 'Hoàn thành • 100%',
                      progress: 1.0,
                      isLocked: false,
                      isCompleted: true,
                    ),
                    _buildLessonCard(
                      title: 'Bài 3: Đồ vật',
                      subtitle: 'Tiến độ • 70%',
                      progress: 0.7,
                      isLocked: false,
                      isCompleted: false,
                    ),
                    _buildLessonCard(
                      title: 'Bài 4: Cụm từ cơ bản',
                      subtitle: 'Khóa • Yêu cầu: Bài 3',
                      progress: 0.0,
                      isLocked: true,
                      isCompleted: false,
                    ),
                    _buildLessonCard(
                      title: 'Bài 5: Số đếm',
                      subtitle: 'Khóa • Yêu cầu: Bài 4',
                      progress: 0.0,
                      isLocked: true,
                      isCompleted: false,
                    ),
                    _buildLessonCard(
                      title: 'Bài 6: Màu sắc',
                      subtitle: 'Khóa • Yêu cầu: Bài 5',
                      progress: 0.0,
                      isLocked: true,
                      isCompleted: false,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Unlock Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.success.withValues(alpha: 0.2),
                        AppColors.success.withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                    border: Border.all(color: AppColors.success, width: 1),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.emoji_events,
                        color: AppColors.success,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Hoàn thành Bài 3 để mở khóa Bài 4',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showStreakCalendarDialog(BuildContext context, UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (context) => _StreakCalendarDialog(userProvider: userProvider),
    );
  }

  Widget _buildLessonCard({
    required String title,
    required String subtitle,
    required double progress,
    required bool isLocked,
    required bool isCompleted,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: isCompleted
              ? AppColors.success.withValues(alpha: 0.5)
              : AppColors.borderLight,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isLocked
                  ? Colors.grey.shade800
                  : isCompleted
                  ? AppColors.success.withValues(alpha: 0.2)
                  : AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: Icon(
              isLocked
                  ? Icons.lock
                  : isCompleted
                  ? Icons.check_circle
                  : Icons.play_circle_outline,
              color: isLocked
                  ? Colors.grey.shade600
                  : isCompleted
                  ? AppColors.success
                  : AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isLocked ? Colors.grey.shade600 : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                ),
              ],
            ),
          ),
          if (!isLocked && !isCompleted)
            Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            )
          else if (isCompleted)
            const Icon(Icons.star, color: Colors.amber, size: 20)
          else
            Icon(Icons.lock, color: Colors.grey.shade600, size: 18),
        ],
      ),
    );
  }
}

/// Dialog hiển thị lịch streak với khả năng chọn tháng/năm
class _StreakCalendarDialog extends StatefulWidget {
  final UserProvider userProvider;

  const _StreakCalendarDialog({required this.userProvider});

  @override
  State<_StreakCalendarDialog> createState() => _StreakCalendarDialogState();
}

class _StreakCalendarDialogState extends State<_StreakCalendarDialog> {
  late int _selectedYear;
  late int _selectedMonth;
  List<DateTime> _streakDates = [];
  bool _isLoading = false;

  final List<String> _monthNames = [
    'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4',
    'Tháng 5', 'Tháng 6', 'Tháng 7', 'Tháng 8',
    'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
    _streakDates = widget.userProvider.streakDates;
  }

  Future<void> _loadStreakDates() async {
    setState(() => _isLoading = true);
    
    final authProvider = context.read<AuthProvider>();
    final uid = authProvider.user?.uid;
    
    if (uid != null && uid.isNotEmpty) {
      final dates = await widget.userProvider.fetchStreakDatesForMonth(
        uid, _selectedYear, _selectedMonth,
      );
      setState(() {
        _streakDates = dates;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _previousMonth() {
    setState(() {
      if (_selectedMonth == 1) {
        _selectedMonth = 12;
        _selectedYear--;
      } else {
        _selectedMonth--;
      }
    });
    _loadStreakDates();
  }

  void _nextMonth() {
    final now = DateTime.now();
    // Không cho phép chọn tháng trong tương lai
    if (_selectedYear > now.year || 
        (_selectedYear == now.year && _selectedMonth >= now.month)) {
      return;
    }
    
    setState(() {
      if (_selectedMonth == 12) {
        _selectedMonth = 1;
        _selectedYear++;
      } else {
        _selectedMonth++;
      }
    });
    _loadStreakDates();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final canGoNext = !(_selectedYear > now.year || 
        (_selectedYear == now.year && _selectedMonth >= now.month));

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFFFD93D)],
                      ).createShader(bounds),
                      child: const Icon(
                        Icons.local_fire_department,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Lịch Streak',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Month/Year selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: Icon(
                    Icons.chevron_left,
                    color: Colors.grey.shade400,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _showMonthYearPicker(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D3748),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_monthNames[_selectedMonth - 1]} $_selectedYear',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: canGoNext ? _nextMonth : null,
                  icon: Icon(
                    Icons.chevron_right,
                    color: canGoNext ? Colors.grey.shade400 : Colors.grey.shade700,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Calendar grid với header
            _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : _buildCalendarGrid(),
          ],
        ),
      ),
    );
  }

  void _showMonthYearPicker() {
    final now = DateTime.now();
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Chọn tháng/năm',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  // Month picker
                  Expanded(
                    child: ListWheelScrollView.useDelegate(
                      itemExtent: 40,
                      controller: FixedExtentScrollController(
                        initialItem: _selectedMonth - 1,
                      ),
                      onSelectedItemChanged: (index) {
                        setState(() => _selectedMonth = index + 1);
                      },
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: 12,
                        builder: (context, index) {
                          final isDisabled = _selectedYear == now.year && index + 1 > now.month;
                          return Center(
                            child: Text(
                              _monthNames[index],
                              style: TextStyle(
                                color: isDisabled ? Colors.grey.shade700 : Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Year picker
                  Expanded(
                    child: ListWheelScrollView.useDelegate(
                      itemExtent: 40,
                      controller: FixedExtentScrollController(
                        initialItem: now.year - _selectedYear + 5,
                      ),
                      onSelectedItemChanged: (index) {
                        setState(() => _selectedYear = now.year - index + 5);
                      },
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: 10,
                        builder: (context, index) {
                          final year = now.year - index + 5;
                          final isDisabled = year > now.year;
                          return Center(
                            child: Text(
                              '$year',
                              style: TextStyle(
                                color: isDisabled ? Colors.grey.shade700 : Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _loadStreakDates();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Xác nhận',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDayOfMonth = DateTime(_selectedYear, _selectedMonth, 1);
    final lastDayOfMonth = DateTime(_selectedYear, _selectedMonth + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final startWeekday = firstDayOfMonth.weekday; // 1 = Monday, 7 = Sunday
    final now = DateTime.now();

    // Tính số tuần cần hiển thị
    final totalCells = (startWeekday - 1) + daysInMonth;
    final numRows = (totalCells / 7).ceil() + 1; // +1 cho header

    return Table(
      defaultColumnWidth: const FixedColumnWidth(38),
      children: List.generate(numRows, (rowIndex) {
        if (rowIndex == 0) {
          // Header row
          return TableRow(
            children: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']
                .map((day) => Container(
                      height: 32,
                      alignment: Alignment.center,
                      child: Text(
                        day,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ))
                .toList(),
          );
        }

        // Data rows
        return TableRow(
          children: List.generate(7, (colIndex) {
            final cellIndex = (rowIndex - 1) * 7 + colIndex;
            final dayNumber = cellIndex - (startWeekday - 2);

            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox(height: 38);
            }

            final date = DateTime(_selectedYear, _selectedMonth, dayNumber);
            final hasStreak = _streakDates.any((d) =>
                d.year == date.year &&
                d.month == date.month &&
                d.day == date.day);
            final isToday = date.year == now.year &&
                date.month == now.month &&
                date.day == now.day;

            return Container(
              height: 38,
              alignment: Alignment.center,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasStreak
                      ? null
                      : (isToday ? const Color(0xFF2D3748) : null),
                  gradient: hasStreak
                      ? const RadialGradient(
                          colors: [Color(0xFFFF8C42), Color(0xFFFF6B35)],
                          radius: 0.85,
                        )
                      : null,
                  border: isToday && !hasStreak
                      ? Border.all(color: Colors.orange.shade400, width: 1.5)
                      : null,
                  boxShadow: hasStreak
                      ? [
                          BoxShadow(
                            color: Colors.orange.withValues(alpha: 0.4),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: hasStreak
                      ? const Icon(
                          Icons.local_fire_department,
                          color: Colors.white,
                          size: 16,
                        )
                      : Text(
                          '$dayNumber',
                          style: TextStyle(
                            color: isToday
                                ? Colors.orange.shade400
                                : Colors.grey.shade600,
                            fontSize: 12,
                            fontWeight:
                                isToday ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}
