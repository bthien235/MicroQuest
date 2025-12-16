import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Dialog hiển thị mã chia sẻ với QR code
/// Có thể dùng cho cả Class và Lesson
class ShareCodeDialog extends StatefulWidget {
  final String initialCode;
  final String title;
  final String description;
  final Future<String?> Function()? onGenerateNewCode;

  const ShareCodeDialog({
    super.key,
    required this.initialCode,
    required this.title,
    required this.description,
    this.onGenerateNewCode,
  });

  /// Hiển thị dialog chia sẻ mã
  static void show({
    required BuildContext context,
    required String code,
    required String title,
    required String description,
    Future<String?> Function()? onGenerateNewCode,
  }) {
    showDialog(
      context: context,
      builder: (context) => ShareCodeDialog(
        initialCode: code,
        title: title,
        description: description,
        onGenerateNewCode: onGenerateNewCode,
      ),
    );
  }

  @override
  State<ShareCodeDialog> createState() => _ShareCodeDialogState();
}

class _ShareCodeDialogState extends State<ShareCodeDialog> {
  late String _currentCode;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _currentCode = widget.initialCode;
  }

  Future<void> _handleGenerateNewCode() async {
    if (widget.onGenerateNewCode == null || _isGenerating) return;

    setState(() {
      _isGenerating = true;
    });

    try {
      final newCode = await widget.onGenerateNewCode!();

      if (newCode != null && mounted) {
        setState(() {
          _currentCode = newCode;
          _isGenerating = false;
        });
      } else if (mounted) {
        setState(() {
          _isGenerating = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lỗi khi tạo mã mới'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.9).clamp(280.0, 400.0);

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Container(
        width: dialogWidth,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              widget.title,
              style: AppTextStyles.heading2.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            // Description
            Text(
              widget.description,
              style: const TextStyle(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // QR Code with loading overlay
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusMedium),
                  ),
                  child: QrImageView(
                    data: _currentCode,
                    version: QrVersions.auto,
                    size: 180,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                ),
                if (_isGenerating)
                  Container(
                    width: 212,
                    height: 212,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMedium),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            // Share code text
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _currentCode,
                    style: AppTextStyles.heading2.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.copy, color: AppColors.primary),
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _currentCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã sao chép mã'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.onGenerateNewCode != null) ...[
                  TextButton(
                    onPressed: _isGenerating ? null : _handleGenerateNewCode,
                    child: Text(
                      _isGenerating ? 'Đang tạo...' : 'Tạo mã mới',
                      style: TextStyle(
                        color: _isGenerating
                            ? AppColors.textSecondary
                            : AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Đóng',
                    style: TextStyle(color: AppColors.textSecondary),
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
