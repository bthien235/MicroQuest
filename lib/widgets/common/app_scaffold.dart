import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

/// Reusable scaffold with consistent AppBar styling
/// Reduces code duplication across screens
class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  
  /// Whether to wrap body with SafeArea
  /// Defaults to true for safe area handling
  final bool useSafeArea;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.showBackButton = true,
    this.onBack,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.useSafeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final bodyWidget = useSafeArea
        ? SafeArea(
            top: false, // AppBar handles top safe area
            child: body,
          )
        : body;

    return Scaffold(
      backgroundColor: backgroundColor ?? AppColors.primaryBackground,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBackground,
        elevation: AppDimensions.appBarElevation,
        leading: showBackButton
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
                onPressed: onBack ?? () => Navigator.pop(context),
              )
            : null,
        title: Text(title, style: AppTextStyles.heading2),
        actions: actions,
      ),
      body: bodyWidget,
      floatingActionButton: floatingActionButton,
    );
  }
}
