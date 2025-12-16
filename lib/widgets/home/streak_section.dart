import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Widget hiển thị streak section với icon lửa và các ngày trong tuần
class StreakSection extends StatelessWidget {
  final int streak;
  final List<bool> streakDays;
  final VoidCallback? onViewCalendar;

  static const List<String> _dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  const StreakSection({
    super.key,
    required this.streak,
    required this.streakDays,
    this.onViewCalendar,
  });

  bool get _hasBurnedToday {
    final todayIndex = DateTime.now().weekday - 1;
    return streakDays.isNotEmpty &&
        todayIndex >= 0 &&
        todayIndex < streakDays.length &&
        streakDays[todayIndex];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight, width: 1),
        ),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildWeekDays(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        _buildFireIcon(),
        const SizedBox(width: 16),
        _buildStreakInfo(),
        _buildViewCalendarButton(),
      ],
    );
  }


  Widget _buildFireIcon() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _hasBurnedToday
            ? RadialGradient(
                colors: [
                  Colors.orange.withValues(alpha: 0.3),
                  Colors.transparent,
                ],
                radius: 0.8,
              )
            : null,
        color: _hasBurnedToday ? null : const Color(0xFF2D3748),
        boxShadow: _hasBurnedToday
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
      child: _hasBurnedToday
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
                color: AppColors.textPrimary,
              ),
            )
          : Icon(
              Icons.local_fire_department,
              size: 44,
              color: Colors.grey.shade600,
            ),
    );
  }

  Widget _buildStreakInfo() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$streak',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'ngày streak',
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildViewCalendarButton() {
    return InkWell(
      onTap: onViewCalendar,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          Icons.visibility_outlined,
          color: Colors.grey.shade500,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildWeekDays() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (index) {
        final isActive = streakDays.isNotEmpty && 
            index < streakDays.length && 
            streakDays[index];
        return _buildDayItem(index, isActive);
      }),
    );
  }

  Widget _buildDayItem(int index, bool isActive) {
    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? null : const Color(0xFF2D3748),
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
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFFFFD93D),
                      AppColors.textPrimary,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ).createShader(bounds),
                  child: const Icon(
                    Icons.local_fire_department,
                    size: 22,
                    color: AppColors.textPrimary,
                  ),
                )
              : null,
        ),
        const SizedBox(height: 6),
        Text(
          _dayLabels[index],
          style: TextStyle(
            color: isActive ? Colors.orange.shade300 : Colors.grey.shade600,
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
