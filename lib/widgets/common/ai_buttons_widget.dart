import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/ai_suggestion_provider.dart';

/// Unified AI buttons widget for both class and studyset creation
/// Supports two modes: class suggestion and lesson suggestion
class AIButtonsWidget extends StatelessWidget {
  final VoidCallback onUploadDocument;
  final VoidCallback onAISuggestion;
  
  /// If true, uses lessonSuggestionState; otherwise uses suggestionState
  final bool isLessonMode;
  
  /// Optional padding around the widget
  final EdgeInsetsGeometry? padding;

  const AIButtonsWidget({
    super.key,
    required this.onUploadDocument,
    required this.onAISuggestion,
    this.isLessonMode = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AISuggestionProvider>(
      builder: (context, aiProvider, child) {
        final isProcessing = isLessonMode
            ? aiProvider.lessonSuggestionState.isLoading
            : aiProvider.suggestionState.isLoading;
        final hasUploadedFile = aiProvider.hasUploadedFile;
        final errorMessage = isLessonMode
            ? aiProvider.lessonSuggestionState.errorMessage
            : aiProvider.suggestionState.errorMessage;
        final hasError = isLessonMode
            ? aiProvider.lessonSuggestionState.isError
            : aiProvider.suggestionState.isError;

        Widget content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildButtonRow(isProcessing, hasUploadedFile),
            _buildUploadedFileInfo(aiProvider, hasUploadedFile),
            _buildProgressMessage(aiProvider, isProcessing),
            if (hasError) _buildErrorMessage(errorMessage),
          ],
        );

        if (padding != null) {
          return Padding(padding: padding!, child: content);
        }
        return content;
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
        const SizedBox(width: AppDimensions.spaceMedium),
        Expanded(
          child: _AISuggestionButton(
            isProcessing: isProcessing,
            onPressed: onAISuggestion,
          ),
        ),
      ],
    );
  }

  Widget _buildUploadedFileInfo(
    AISuggestionProvider aiProvider,
    bool hasUploadedFile,
  ) {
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
          const SizedBox(width: AppDimensions.spaceXSmall),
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

  Widget _buildProgressMessage(
    AISuggestionProvider aiProvider,
    bool isProcessing,
  ) {
    if (!isProcessing || aiProvider.progressMessage == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        aiProvider.progressMessage!,
        style: AppTextStyles.caption.copyWith(color: AppColors.primary),
      ),
    );
  }

  Widget _buildErrorMessage(String? message) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        message ?? 'Có lỗi xảy ra',
        style: AppTextStyles.caption.copyWith(color: AppColors.error),
      ),
    );
  }
}

/// Upload document button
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
          color: hasUploadedFile
              ? AppColors.success
              : AppColors.borderTransparent,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
      ),
    );
  }
}

/// AI suggestion button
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
