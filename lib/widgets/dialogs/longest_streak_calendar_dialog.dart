import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/providers/user_provider.dart';
import 'package:microquest/api/learning_activity_api.dart';

/// Dialog hiển thị lịch chuỗi dài nhất
class LongestStreakCalendarDialog extends StatefulWidget {
  final UserProvider userProvider;
  final int longestStreak;

  const LongestStreakCalendarDialog({
    super.key,
    required this.userProvider,
    required this.longestStreak,
  });

  static void show(
    BuildContext context,
    UserProvider userProvider,
    int longestStreak,
  ) {
    showDialog(
      context: context,
      builder: (context) => LongestStreakCalendarDialog(
        userProvider: userProvider,
        longestStreak: longestStreak,
      ),
    );
  }

  @override
  State<LongestStreakCalendarDialog> createState() =>
      _LongestStreakCalendarDialogState();
}

class _LongestStreakCalendarDialogState
    extends State<LongestStreakCalendarDialog> {
  late int _selectedYear;
  late int _selectedMonth;
  List<DateTime> _streakDates = [];
  bool _isLoading = true;

  final LearningActivityApi _learningActivityApi = LearningActivityApi();

  static const List<String> _monthNames = [
    'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4',
    'Tháng 5', 'Tháng 6', 'Tháng 7', 'Tháng 8',
    'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12',
  ];

  static const List<String> _dayHeaders = [
    'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
    _findLongestStreakMonth();
  }

  /// Tìm tháng chứa chuỗi dài nhất
  Future<void> _findLongestStreakMonth() async {
    final authProvider = context.read<AuthProvider>();
    final uid = authProvider.user?.uid;

    if (uid == null || uid.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    // Tìm trong 12 tháng gần nhất
    final now = DateTime.now();
    List<DateTime> allStreakDates = [];

    for (int i = 0; i < 12; i++) {
      final targetDate = DateTime(now.year, now.month - i, 1);
      final dates = await _learningActivityApi.getMonthlyStreakDates(
        uid,
        year: targetDate.year,
        month: targetDate.month,
      );
      allStreakDates.addAll(dates);
    }

    // Sắp xếp theo ngày
    allStreakDates.sort((a, b) => a.compareTo(b));

    // Tìm chuỗi dài nhất
    if (allStreakDates.isNotEmpty) {
      int maxStreak = 1;
      int currentStreak = 1;
      DateTime maxStreakStart = allStreakDates.first;
      DateTime currentStreakStart = allStreakDates.first;

      for (int i = 1; i < allStreakDates.length; i++) {
        final diff = allStreakDates[i].difference(allStreakDates[i - 1]).inDays;
        if (diff == 1) {
          currentStreak++;
          if (currentStreak > maxStreak) {
            maxStreak = currentStreak;
            maxStreakStart = currentStreakStart;
          }
        } else {
          currentStreak = 1;
          currentStreakStart = allStreakDates[i];
        }
      }

      _selectedYear = maxStreakStart.year;
      _selectedMonth = maxStreakStart.month;
    }

    await _loadStreakDates();
  }

  Future<void> _loadStreakDates() async {
    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final uid = authProvider.user?.uid;

    if (uid != null && uid.isNotEmpty) {
      final dates = await widget.userProvider.fetchStreakDatesForMonth(
        uid,
        _selectedYear,
        _selectedMonth,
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

  bool get _canGoNext {
    final now = DateTime.now();
    return !(_selectedYear > now.year ||
        (_selectedYear == now.year && _selectedMonth >= now.month));
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = screenSize.width * 0.9;
    final maxDialogHeight = screenSize.height * 0.8;

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Container(
        width: dialogWidth.clamp(280.0, 400.0),
        constraints: BoxConstraints(maxHeight: maxDialogHeight),
        padding: const EdgeInsets.all(AppDimensions.cardPadding),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildStreakInfo(),
              const SizedBox(height: 16),
              _buildMonthSelector(),
              const SizedBox(height: 16),
              _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : _buildCalendarGrid(dialogWidth.clamp(280.0, 400.0)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFF6B35), Color(0xFFFFD93D)],
              ).createShader(bounds),
              child: const Icon(
                Icons.emoji_events,
                color: AppColors.textPrimary,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Chuỗi dài nhất',
              style: AppTextStyles.heading3,
            ),
          ],
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close, color: Colors.grey.shade400),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildStreakInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.local_fire_department,
            color: Colors.orange,
            size: 28,
          ),
          const SizedBox(width: 8),
          Text(
            '${widget.longestStreak} ngày',
            style: const TextStyle(
              color: Colors.orange,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _previousMonth,
          icon: Icon(Icons.chevron_left, color: Colors.grey.shade400),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _showMonthYearPicker,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF2D3748),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${_monthNames[_selectedMonth - 1]} $_selectedYear',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _canGoNext ? _nextMonth : null,
          icon: Icon(
            Icons.chevron_right,
            color: _canGoNext ? Colors.grey.shade400 : Colors.grey.shade700,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  void _showMonthYearPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _MonthYearPickerSheet(
        selectedMonth: _selectedMonth,
        selectedYear: _selectedYear,
        monthNames: _monthNames,
        onConfirm: (month, year) {
          setState(() {
            _selectedMonth = month;
            _selectedYear = year;
          });
          _loadStreakDates();
        },
      ),
    );
  }

  Widget _buildCalendarGrid(double dialogWidth) {
    final firstDayOfMonth = DateTime(_selectedYear, _selectedMonth, 1);
    final lastDayOfMonth = DateTime(_selectedYear, _selectedMonth + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final startWeekday = firstDayOfMonth.weekday;
    final now = DateTime.now();

    final totalCells = (startWeekday - 1) + daysInMonth;
    final numRows = (totalCells / 7).ceil() + 1;

    // Calculate cell width based on dialog width (accounting for padding)
    final availableWidth = dialogWidth - (AppDimensions.cardPadding * 2);
    final cellWidth = (availableWidth / 7).clamp(32.0, 42.0);

    return Table(
      defaultColumnWidth: FixedColumnWidth(cellWidth),
      children: List.generate(numRows, (rowIndex) {
        if (rowIndex == 0) {
          return _buildHeaderRow(cellWidth);
        }
        return _buildDataRow(rowIndex, startWeekday, daysInMonth, now, cellWidth);
      }),
    );
  }

  TableRow _buildHeaderRow(double cellWidth) {
    final cellHeight = (cellWidth * 0.85).clamp(28.0, 36.0);
    return TableRow(
      children: _dayHeaders
          .map((day) => Container(
                height: cellHeight,
                alignment: Alignment.center,
                child: Text(
                  day,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: cellWidth < 36 ? 10 : 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ))
          .toList(),
    );
  }

  TableRow _buildDataRow(
    int rowIndex,
    int startWeekday,
    int daysInMonth,
    DateTime now,
    double cellWidth,
  ) {
    final cellHeight = cellWidth.clamp(32.0, 42.0);
    return TableRow(
      children: List.generate(7, (colIndex) {
        final cellIndex = (rowIndex - 1) * 7 + colIndex;
        final dayNumber = cellIndex - (startWeekday - 2);

        if (dayNumber < 1 || dayNumber > daysInMonth) {
          return SizedBox(height: cellHeight);
        }

        final date = DateTime(_selectedYear, _selectedMonth, dayNumber);
        final hasStreak = _streakDates.any((d) =>
            d.year == date.year && d.month == date.month && d.day == date.day);
        final isToday = date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;

        return _buildDayCell(dayNumber, hasStreak, isToday, cellWidth);
      }),
    );
  }

  Widget _buildDayCell(int dayNumber, bool hasStreak, bool isToday, double cellWidth) {
    final cellHeight = cellWidth.clamp(32.0, 42.0);
    final innerSize = (cellWidth * 0.85).clamp(28.0, 36.0);
    final iconSize = cellWidth < 36 ? 14.0 : 16.0;
    final fontSize = cellWidth < 36 ? 10.0 : 12.0;

    return Container(
      height: cellHeight,
      alignment: Alignment.center,
      child: Container(
        width: innerSize,
        height: innerSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: hasStreak ? null : (isToday ? const Color(0xFF2D3748) : null),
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
              ? Icon(
                  Icons.local_fire_department,
                  color: AppColors.textPrimary,
                  size: iconSize,
                )
              : Text(
                  '$dayNumber',
                  style: TextStyle(
                    color:
                        isToday ? Colors.orange.shade400 : Colors.grey.shade600,
                    fontSize: fontSize,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Bottom sheet để chọn tháng/năm
class _MonthYearPickerSheet extends StatefulWidget {
  final int selectedMonth;
  final int selectedYear;
  final List<String> monthNames;
  final void Function(int month, int year) onConfirm;

  const _MonthYearPickerSheet({
    required this.selectedMonth,
    required this.selectedYear,
    required this.monthNames,
    required this.onConfirm,
  });

  @override
  State<_MonthYearPickerSheet> createState() => _MonthYearPickerSheetState();
}

class _MonthYearPickerSheetState extends State<_MonthYearPickerSheet> {
  late int _month;
  late int _year;

  @override
  void initState() {
    super.initState();
    _month = widget.selectedMonth;
    _year = widget.selectedYear;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(AppDimensions.cardPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Chọn tháng/năm',
            style: AppTextStyles.heading3.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    itemExtent: 40,
                    controller: FixedExtentScrollController(
                      initialItem: _month - 1,
                    ),
                    onSelectedItemChanged: (index) {
                      setState(() => _month = index + 1);
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: 12,
                      builder: (context, index) {
                        final isDisabled =
                            _year == now.year && index + 1 > now.month;
                        return Center(
                          child: Text(
                            widget.monthNames[index],
                            style: TextStyle(
                              color: isDisabled
                                  ? Colors.grey.shade700
                                  : AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    itemExtent: 40,
                    controller: FixedExtentScrollController(
                      initialItem: now.year - _year + 5,
                    ),
                    onSelectedItemChanged: (index) {
                      setState(() => _year = now.year - index + 5);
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
                              color: isDisabled
                                  ? Colors.grey.shade700
                                  : AppColors.textPrimary,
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
                widget.onConfirm(_month, _year);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade600,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Xác nhận',
                style:
                    AppTextStyles.button.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
