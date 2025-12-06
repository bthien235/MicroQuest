import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

/// Dialog nhập mã phòng match
class JoinMatchRoomDialog extends StatefulWidget {
  final Function(String code) onJoin;

  const JoinMatchRoomDialog({
    super.key,
    required this.onJoin,
  });

  @override
  State<JoinMatchRoomDialog> createState() => _JoinMatchRoomDialogState();
}

class _JoinMatchRoomDialogState extends State<JoinMatchRoomDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tham gia phòng', style: AppTextStyles.heading2),
              const SizedBox(height: AppDimensions.spaceDefault),
              const Text(
                'Nhập mã phòng 6 số để tham gia',
                style: AppTextStyles.body2,
              ),
              const SizedBox(height: AppDimensions.spaceLarge),
              
              TextFormField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                style: AppTextStyles.heading1.copyWith(
                  letterSpacing: 8,
                  color: AppColors.primary,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: InputDecoration(
                  hintText: '000000',
                  hintStyle: AppTextStyles.heading1.copyWith(
                    letterSpacing: 8,
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                  ),
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.secondaryBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập mã phòng';
                  }
                  if (value.length != 6) {
                    return 'Mã phòng phải có 6 số';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: AppDimensions.spaceLarge),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Hủy'),
                  ),
                  const SizedBox(width: AppDimensions.spaceDefault),
                  ElevatedButton(
                    onPressed: _handleJoin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text('Tham gia', style: AppTextStyles.button),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleJoin() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop();
      widget.onJoin(_controller.text.trim());
    }
  }
}
