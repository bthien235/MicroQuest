import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

/// Dialog nhập mã phòng để tham gia test
class JoinTestRoomDialog extends StatefulWidget {
  final Function(String code) onJoin;

  const JoinTestRoomDialog({
    super.key,
    required this.onJoin,
  });

  @override
  State<JoinTestRoomDialog> createState() => _JoinTestRoomDialogState();
}

class _JoinTestRoomDialogState extends State<JoinTestRoomDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleJoin() {
    final code = _controller.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Vui lòng nhập mã phòng');
      return;
    }
    if (code.length != 6 || !RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'Mã phòng phải là 6 chữ số');
      return;
    }
    Navigator.of(context).pop();
    widget.onJoin(code);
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
          children: [
            const Icon(
              Icons.meeting_room,
              size: AppDimensions.iconHuge,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppDimensions.spaceDefault),
            const Text('Tham gia phòng kiểm tra', style: AppTextStyles.heading2),
            const SizedBox(height: AppDimensions.spaceSmall),
            const Text(
              'Nhập mã 6 số để vào phòng',
              style: AppTextStyles.body2,
            ),
            const SizedBox(height: AppDimensions.spaceLarge),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              style: AppTextStyles.heading1.copyWith(letterSpacing: 8),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: '000000',
                hintStyle: AppTextStyles.heading1.copyWith(
                  color: AppColors.textHint,
                  letterSpacing: 8,
                ),
                counterText: '',
                filled: true,
                fillColor: AppColors.inputBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                  borderSide: BorderSide.none,
                ),
                errorText: _error,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: AppDimensions.spaceLarge),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Hủy',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceDefault),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handleJoin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingMedium,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                      ),
                    ),
                    child: const Text('Tham gia', style: AppTextStyles.button),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
