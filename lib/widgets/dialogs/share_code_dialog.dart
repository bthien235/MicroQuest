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
            backgroundColor: AppColors.error,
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
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = (screenSize.width * 0.9).clamp(280.0, 400.0);
    // Responsive QR size based on screen width
    final qrSize = (screenSize.width * 0.4).clamp(140.0, 180.0);
    final qrContainerSize = qrSize + AppDimensions.paddingLarge * 2;

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: screenSize.height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Container(
            width: dialogWidth,
            padding: const EdgeInsets.all(AppDimensions.paddingLarge),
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
                const SizedBox(height: AppDimensions.spaceMedium),
                // Description
                Text(
                  widget.description,
                  style: AppTextStyles.body2,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimensions.paddingLarge),
                // QR Code with loading overlay
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.all(AppDimensions.paddingMedium),
                      decoration: BoxDecoration(
                        color: AppColors.textPrimary,
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusMedium),
                      ),
                      child: QrImageView(
                        data: _currentCode,
                        version: QrVersions.auto,
                        size: qrSize,
                        backgroundColor: AppColors.textPrimary,
                        errorCorrectionLevel: QrErrorCorrectLevel.M,
                      ),
                    ),
                    if (_isGenerating)
                      Container(
                        width: qrContainerSize,
                        height: qrContainerSize,
                        decoration: BoxDecoration(
                          color: AppColors.overlayDark.withValues(alpha: 0.54),
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusMedium),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceLarge),
                // Share code text
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingMedium,
                    vertical: AppDimensions.spaceMedium,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBackground,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusMedium),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          _currentCode,
                          style: AppTextStyles.heading2.copyWith(
                            color: AppColors.primary,
                            letterSpacing: 2,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceMedium),
                      IconButton(
                        icon:
                            const Icon(Icons.copy, color: AppColors.primary),
                        iconSize: AppDimensions.iconMedium,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _currentCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Đã sao chép mã'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingLarge),
                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (widget.onGenerateNewCode != null) ...[
                      TextButton(
                        onPressed:
                            _isGenerating ? null : _handleGenerateNewCode,
                        child: Text(
                          _isGenerating ? 'Đang tạo...' : 'Tạo mã mới',
                          style: AppTextStyles.button.copyWith(
                            color: _isGenerating
                                ? AppColors.textSecondary
                                : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.paddingSmall),
                    ],
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Đóng',
                        style: AppTextStyles.button.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
