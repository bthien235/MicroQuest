import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

/// Dialog cấu hình game match
class MatchConfigDialog extends StatefulWidget {
  final int maxCards;
  final Function(int cardCount, int gameDuration, bool isMultiplayer) onStart;

  const MatchConfigDialog({
    super.key,
    required this.maxCards,
    required this.onStart,
  });

  @override
  State<MatchConfigDialog> createState() => _MatchConfigDialogState();
}

class _MatchConfigDialogState extends State<MatchConfigDialog> {
  late int _cardCount;
  int _gameDuration = 60; // Mặc định 60 giây

  final List<int> _durationOptions = [30, 60, 90, 120, 180, 300];

  @override
  void initState() {
    super.initState();
    // Mặc định 6 cặp thẻ hoặc tối đa có thể
    _cardCount = widget.maxCards >= 6 ? 6 : widget.maxCards;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cấu hình ghép thẻ', style: AppTextStyles.heading2),
            const SizedBox(height: AppDimensions.spaceLarge),
            
            // Số cặp thẻ
            Text('Số cặp thẻ: $_cardCount', style: AppTextStyles.body1),
            const SizedBox(height: AppDimensions.spaceSmall),
            Slider(
              value: _cardCount.toDouble(),
              min: 4,
              max: widget.maxCards.toDouble().clamp(4, 12),
              divisions: (widget.maxCards.clamp(4, 12) - 4).clamp(1, 8),
              activeColor: AppColors.primary,
              inactiveColor: AppColors.borderLight,
              onChanged: (value) {
                setState(() => _cardCount = value.round());
              },
            ),
            
            const SizedBox(height: AppDimensions.spaceDefault),
            
            // Thời gian chơi
            const Text('Thời gian chơi:', style: AppTextStyles.body1),
            const SizedBox(height: AppDimensions.spaceSmall),
            Wrap(
              spacing: AppDimensions.paddingSmall,
              runSpacing: AppDimensions.paddingSmall,
              children: _durationOptions.map((duration) {
                final isSelected = _gameDuration == duration;
                return ChoiceChip(
                  label: Text(_formatDuration(duration)),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.secondaryBackground,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _gameDuration = duration);
                    }
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: AppDimensions.spaceLarge),
            
            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Hủy'),
                ),
                const SizedBox(width: AppDimensions.spaceDefault),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onStart(_cardCount, _gameDuration, false);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text('Bắt đầu', style: AppTextStyles.button),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (remainingSeconds == 0) return '${minutes}p';
    return '${minutes}p ${remainingSeconds}s';
  }
}
