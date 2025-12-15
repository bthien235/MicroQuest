import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

/// Enum cho loại phòng
enum RoomType {
  testRoom,
  matchRoom,
}

/// Kết quả từ dialog
class JoinRoomResult {
  final RoomType roomType;
  final String roomCode;

  JoinRoomResult({
    required this.roomType,
    required this.roomCode,
  });
}

/// Dialog chọn loại phòng và nhập mã để tham gia
class JoinRoomDialog extends StatefulWidget {
  const JoinRoomDialog({super.key});

  @override
  State<JoinRoomDialog> createState() => _JoinRoomDialogState();
}

class _JoinRoomDialogState extends State<JoinRoomDialog> {
  final TextEditingController _codeController = TextEditingController();
  RoomType _selectedType = RoomType.testRoom;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: const Text(
        'Vào phòng',
        style: TextStyle(color: AppColors.textPrimary),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chọn loại phòng:',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppDimensions.spaceSmall),
          Row(
            children: [
              Expanded(
                child: _buildTypeOption(
                  label: 'Kiểm tra',
                  icon: Icons.quiz,
                  isSelected: _selectedType == RoomType.testRoom,
                  onTap: () => setState(() => _selectedType = RoomType.testRoom),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSmall),
              Expanded(
                child: _buildTypeOption(
                  label: 'Ghép thẻ',
                  icon: Icons.extension,
                  isSelected: _selectedType == RoomType.matchRoom,
                  onTap: () => setState(() => _selectedType = RoomType.matchRoom),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              color: AppColors.textPrimary,
              letterSpacing: 4,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: 'Nhập mã 6 số',
              hintStyle: const TextStyle(color: AppColors.textHint),
              counterText: '',
              filled: true,
              fillColor: AppColors.secondaryBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                borderSide: BorderSide.none,
              ),
              prefixIcon: Icon(
                _selectedType == RoomType.testRoom ? Icons.quiz : Icons.extension,
                color: _selectedType == RoomType.testRoom
                    ? AppColors.primary
                    : AppColors.info,
              ),
            ),
          ),
        ],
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
            backgroundColor: _selectedType == RoomType.testRoom
                ? AppColors.primary
                : AppColors.info,
          ),
          child: const Text('Tham gia'),
        ),
      ],
    );
  }

  Widget _buildTypeOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = label == 'Kiểm tra' ? AppColors.primary : AppColors.info;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.2)
              : AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isSelected ? color : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? color : AppColors.textSecondary,
              size: AppDimensions.iconLarge,
            ),
            const SizedBox(height: AppDimensions.spaceSmall),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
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

    Navigator.pop(
      context,
      JoinRoomResult(
        roomType: _selectedType,
        roomCode: code,
      ),
    );
  }
}
