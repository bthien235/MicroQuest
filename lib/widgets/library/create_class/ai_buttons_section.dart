import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/providers/ai_suggestion_provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

/// Section chứa các nút AI (Upload document + AI suggestion)
class AIButtonsSection extends StatelessWidget {
  final VoidCallback onUploadDocument;
  final VoidCallback onAISuggestion;

  const AIButtonsSection({
    super.key,
    required this.onUploadDocument,
    required this.onAISuggestion,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AISuggestionProvider>(
      builder: (context, aiProvider, child) {
        final isProcessing = aiProvider.suggestionState.isLoading;
        final hasUploadedFile = aiProvider.hasUploadedFile;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildButtonRow(isProcessing, hasUploadedFile),
            _buildUploadedFileInfo(aiProvider, hasUploadedFile),
            _buildProgressMessage(aiProvider, isProcessing),
            _buildErrorMessage(aiProvider),
          ],
        );
      },
    );
  }

  Widget _buildButtonRow(bool isProcessing, bool hasUploadedFile) {
    return Row(
      children: [
        Expanded(
          child: _UploadButton(
            isProcessing: isProcessing,
            hasUploadedFile: hasUploadedFile,
            onPressed: onUploadDocument,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _AISuggestionButton(
            isProcessing: isProcessing,
            onPressed: onAISuggestion,
          ),
        ),
      ],
    );
  }

  Widget _buildUploadedFileInfo(AISuggestionProvider aiProvider, bool hasUploadedFile) {
    if (!hasUploadedFile || aiProvider.uploadedFile == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Icon(
            Icons.description,
            size: 16,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              aiProvider.uploadedFile!.name,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close,
              size: 16,
              color: AppColors.textSecondary,
            ),
            onPressed: () => aiProvider.clearUploadedFile(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressMessage(AISuggestionProvider aiProvider, bool isProcessing) {
    if (!isProcessing || aiProvider.progressMessage == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        aiProvider.progressMessage!,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildErrorMessage(AISuggestionProvider aiProvider) {
    if (!aiProvider.suggestionState.isError) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        aiProvider.suggestionState.errorMessage ?? 'Có lỗi xảy ra',
        style: AppTextStyles.caption.copyWith(
          color: AppColors.error,
        ),
      ),
    );
  }
}

/// Nút upload tài liệu
class _UploadButton extends StatelessWidget {
  final bool isProcessing;
  final bool hasUploadedFile;
  final VoidCallback onPressed;

  const _UploadButton({
    required this.isProcessing,
    required this.hasUploadedFile,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: isProcessing ? null : onPressed,
      icon: Icon(
        hasUploadedFile ? Icons.check_circle : Icons.upload_file,
        color: hasUploadedFile ? AppColors.success : AppColors.textPrimary,
        size: 20,
      ),
      label: Text(
        hasUploadedFile ? 'Đã tải file' : 'Tải tài liệu',
        style: AppTextStyles.body1.copyWith(
          color: hasUploadedFile ? AppColors.success : AppColors.textPrimary,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingMedium,
        ),
        side: BorderSide(
          color: hasUploadedFile ? AppColors.success : AppColors.borderTransparent,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
      ),
    );
  }
}

/// Nút gợi ý AI
class _AISuggestionButton extends StatelessWidget {
  final bool isProcessing;
  final VoidCallback onPressed;

  const _AISuggestionButton({
    required this.isProcessing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: isProcessing ? null : onPressed,
      icon: isProcessing
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryLight,
              ),
            )
          : const Icon(
              Icons.auto_awesome,
              color: AppColors.primaryLight,
              size: 20,
            ),
      label: Text(
        isProcessing ? 'Đang xử lý...' : 'Gợi ý AI',
        style: AppTextStyles.body1,
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingMedium,
        ),
        side: BorderSide(
          color: AppColors.primaryLight.withValues(alpha: 0.5),
        ),
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
      ),
    );
  }
}
