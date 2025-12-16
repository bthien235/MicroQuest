import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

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
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.cardPadding),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(color: AppColors.borderLight, width: AppDimensions.borderThin),
        ),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: AppDimensions.spaceLarge),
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
        const SizedBox(width: AppDimensions.spaceDefault),
        _buildStreakInfo(),
        _buildViewCalendarButton(),
      ],
    );
  }


  Widget _buildFireIcon() {
    return Container(
      width: AppDimensions.streakIconContainerSize,
      height: AppDimensions.streakIconContainerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _hasBurnedToday
            ? RadialGradient(
                colors: [
                  AppColors.warning.withValues(alpha: 0.3),
                  AppColors.transparent,
                ],
                radius: 0.8,
              )
            : null,
        color: _hasBurnedToday ? null : AppColors.surfaceDark,
        boxShadow: _hasBurnedToday
            ? [
                BoxShadow(
                  color: AppColors.warning.withValues(alpha: 0.4),
                  blurRadius: AppDimensions.spaceDefault,
                  spreadRadius: AppDimensions.borderThick,
                ),
                BoxShadow(
                  color: AppColors.error.withValues(alpha: 0.2),
                  blurRadius: AppDimensions.paddingLarge,
                  spreadRadius: AppDimensions.spaceXSmall,
                ),
              ]
            : null,
      ),
      child: _hasBurnedToday
          ? ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  AppColors.streakOrange,
                  AppColors.streakOrangeLight,
                  AppColors.streakYellow,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.5, 1.0],
              ).createShader(bounds),
              child: const Icon(
                Icons.local_fire_department,
                size: AppDimensions.cardIconContainerSize - 4,
                color: AppColors.textPrimary,
              ),
            )
          : Icon(
              Icons.local_fire_department,
              size: AppDimensions.cardIconContainerSize - 4,
              color: AppColors.grey600,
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
                style: AppTextStyles.displayMedium.copyWith(height: 1),
              ),
              const SizedBox(width: AppDimensions.spaceXSmall + 2),
              Flexible(
                child: Text(
                  'ngày streak',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.grey400,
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
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceXSmall),
        child: Icon(
          Icons.visibility_outlined,
          color: AppColors.grey500,
          size: AppDimensions.iconSmall + 2,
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
          width: AppDimensions.cardIconContainerSmall,
          height: AppDimensions.cardIconContainerSmall,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? null : AppColors.surfaceDark,
            gradient: isActive
                ? const RadialGradient(
                    colors: [
                      AppColors.streakOrangeLight,
                      AppColors.streakOrange,
                    ],
                    radius: 0.85,
                  )
                : null,
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.warning.withValues(alpha: 0.5),
                      blurRadius: AppDimensions.paddingSmall + 2,
                      spreadRadius: AppDimensions.borderThin,
                    ),
                  ]
                : null,
          ),
          child: isActive
              ? ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      AppColors.streakYellow,
                      AppColors.textPrimary,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ).createShader(bounds),
                  child: const Icon(
                    Icons.local_fire_department,
                    size: AppDimensions.iconMedium + 2,
                    color: AppColors.textPrimary,
                  ),
                )
              : null,
        ),
        const SizedBox(height: AppDimensions.spaceXSmall + 2),
        Text(
          _dayLabels[index],
          style: AppTextStyles.textSmall.copyWith(
            color: isActive ? AppColors.streakOrange300 : AppColors.grey600,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
