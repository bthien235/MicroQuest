import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

/// Menu item for FAB menu
class FabMenuItem {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;

  const FabMenuItem({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
  });
}

/// Reusable FAB menu widget with expandable menu items
/// Extracted from ClassDetailsScreen to reduce code duplication
class FabMenu extends StatefulWidget {
  final List<FabMenuItem> menuItems;
  final Color? mainButtonColor;
  final IconData? mainIcon;

  const FabMenu({
    super.key,
    required this.menuItems,
    this.mainButtonColor,
    this.mainIcon,
  });

  @override
  State<FabMenu> createState() => _FabMenuState();
}

class _FabMenuState extends State<FabMenu> {
  bool _isOpen = false;

  void _toggleMenu() {
    setState(() {
      _isOpen = !_isOpen;
    });
  }

  void _closeMenu() {
    if (_isOpen) {
      setState(() {
        _isOpen = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Overlay to close menu when clicking outside
        if (_isOpen)
          GestureDetector(
            onTap: _closeMenu,
            child: Container(color: AppColors.transparent),
          ),

        // Menu items (only visible when open)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          height: _isOpen ? null : 0,
          child: _isOpen
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (int i = 0; i < widget.menuItems.length; i++) ...[
                      _buildMenuItem(widget.menuItems[i]),
                      if (i < widget.menuItems.length - 1)
                        const SizedBox(height: AppDimensions.spaceMedium),
                    ],
                    const SizedBox(height: AppDimensions.spaceMedium),
                  ],
                )
              : const SizedBox.shrink(),
        ),

        // Main FAB button
        FloatingActionButton(
          onPressed: _toggleMenu,
          backgroundColor: widget.mainButtonColor ?? AppColors.primary,
          child: AnimatedRotation(
            duration: const Duration(milliseconds: 200),
            turns: _isOpen ? 0.125 : 0, // Rotate 45 degrees when open
            child: Icon(
              _isOpen ? Icons.close : (widget.mainIcon ?? Icons.add),
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(FabMenuItem item) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceMedium,
              vertical: AppDimensions.paddingSmall,
            ),
            decoration: BoxDecoration(
              color: AppColors.overlayDark,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: Text(
              item.label,
              style: AppTextStyles.buttonSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.spaceMedium),
        FloatingActionButton(
          onPressed: () {
            _closeMenu();
            item.onPressed();
          },
          heroTag: 'fab_${item.label}',
          backgroundColor: item.backgroundColor ?? AppColors.primary,
          child: Icon(item.icon, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
