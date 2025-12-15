import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

/// Dialog đơn giản để nhập mã phòng
/// Dùng khi đã biết loại phòng (test/match)
class RoomCodeInputDialog extends StatefulWidget {
  final String title;
  final Color accentColor;

  const RoomCodeInputDialog({
    super.key,
    this.title = 'Nhập mã phòng',
    this.accentColor = AppColors.primary,
  });

  @override
  State<RoomCodeInputDialog> createState() => _RoomCodeInputDialogState();
}

class _RoomCodeInputDialogState extends State<RoomCodeInputDialog> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: Text(
        widget.title,
        style: const TextStyle(color: AppColors.textPrimary),
      ),
      content: TextField(
        controller: _codeController,
        keyboardType: TextInputType.number,
        maxLength: 6,
        autofocus: true,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          color: AppColors.textPrimary,
          letterSpacing: 8,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: '000000',
          hintStyle: TextStyle(
            color: AppColors.textHint.withValues(alpha: 0.5),
            letterSpacing: 8,
            fontSize: 24,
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
            borderSide: BorderSide(color: widget.accentColor, width: 2),
          ),
        ),
        onSubmitted: (_) => _handleJoin(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Hủy',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: _handleJoin,
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.accentColor,
          ),
          child: const Text('Tham gia'),
        ),
      ],
    );
  }

  void _handleJoin() {
    final code = _codeController.text.trim();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập mã phòng'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã phòng phải là 6 chữ số'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.pop(context, code);
  }
}
