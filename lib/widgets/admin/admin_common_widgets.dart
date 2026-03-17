import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

/// Widget hiển thị thống kê dạng chip
/// Dùng trong các section header của admin
class AdminStatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const AdminStatChip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppDimensions.iconMedium, color: color),
          const SizedBox(width: AppDimensions.spaceSmall),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTextStyles.heading3.copyWith(color: color),
              ),
              Text(
                label,
                style: AppTextStyles.body3.copyWith(color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget hiển thị một dòng chi tiết (label: value)
/// Dùng trong các dialog chi tiết
class AdminDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final double labelWidth;

  const AdminDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.labelWidth = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.marginSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(
              '$label:',
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: AppTextStyles.body1.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget hiển thị header của table
class AdminTableHeader extends StatelessWidget {
  final String text;

  const AdminTableHeader({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Text(
        text,
        style: AppTextStyles.label.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Widget hiển thị cell trong table
class AdminTableCell extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color? iconColor;
  final int maxLines;

  const AdminTableCell({
    super.key,
    required this.text,
    this.icon,
    this.iconColor,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppDimensions.iconSmall, color: iconColor ?? AppColors.textSecondary),
            const SizedBox(width: AppDimensions.spaceSmall),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.body2,
              overflow: TextOverflow.ellipsis,
              maxLines: maxLines,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget hiển thị badge trạng thái
class AdminStatusBadge extends StatelessWidget {
  final bool isActive;
  final String activeText;
  final String inactiveText;

  const AdminStatusBadge({
    super.key,
    required this.isActive,
    this.activeText = 'Hoạt động',
    this.inactiveText = 'Tạm dừng',
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.success : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.cancel,
            size: AppDimensions.iconSmall - 2,
            color: color,
          ),
          const SizedBox(width: AppDimensions.spaceXSmall),
          Text(
            isActive ? activeText : inactiveText,
            style: AppTextStyles.body3.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget container cho section header trong admin
class AdminSectionHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final List<Widget>? stats;
  final List<Widget>? actions;

  const AdminSectionHeader({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.stats,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(
          bottom: BorderSide(color: AppColors.borderLight, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppDimensions.marginMedium,
            runSpacing: AppDimensions.marginSmall,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: iconColor, size: AppDimensions.iconLarge),
                  const SizedBox(width: AppDimensions.marginMedium),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.heading1),
                      const SizedBox(height: AppDimensions.spaceXSmall),
                      Text(subtitle, style: AppTextStyles.body2),
                    ],
                  ),
                ],
              ),
              if (stats != null)
                Wrap(
                  spacing: AppDimensions.marginSmall,
                  runSpacing: AppDimensions.marginSmall,
                  children: stats!,
                ),
            ],
          ),
          if (actions != null) ...[
            const SizedBox(height: AppDimensions.marginMedium),
            Wrap(
              spacing: AppDimensions.marginMedium,
              runSpacing: AppDimensions.marginSmall,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Widget search bar cho admin sections
class AdminSearchBar extends StatelessWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final double? width;
  final double minWidth;
  final double maxWidth;

  const AdminSearchBar({
    super.key,
    required this.hintText,
    required this.onChanged,
    this.width,
    this.minWidth = 200,
    this.maxWidth = 400,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth,
        maxWidth: width ?? maxWidth,
      ),
      child: TextField(
        onChanged: onChanged,
        style: AppTextStyles.body1,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextStyles.body2.copyWith(color: AppColors.textHint),
          prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
          filled: true,
          fillColor: AppColors.inputBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingMedium,
            vertical: AppDimensions.paddingSmall,
          ),
        ),
      ),
    );
  }
}

/// Widget hiển thị empty state cho admin sections
class AdminEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AdminEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: AppDimensions.iconHuge, color: AppColors.textSecondary),
          const SizedBox(height: AppDimensions.marginMedium),
          Text(title, style: AppTextStyles.heading2),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppDimensions.marginSmall),
            TextButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Widget phân trang cho admin tables
class AdminPagination extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final ValueChanged<int> onPageChanged;

  const AdminPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final startItem = totalItems == 0 ? 0 : (currentPage - 1) * itemsPerPage + 1;
    final endItem = (currentPage * itemsPerPage).clamp(0, totalItems);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
        vertical: AppDimensions.paddingMedium,
      ),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(
          top: BorderSide(color: AppColors.borderLight, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Hiển thị $startItem - $endItem / $totalItems',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Row(
            children: [
              // First page
              IconButton(
                onPressed: currentPage > 1 ? () => onPageChanged(1) : null,
                icon: const Icon(Icons.first_page, size: AppDimensions.iconMedium),
                color: AppColors.primary,
                disabledColor: AppColors.textHint,
                tooltip: 'Trang đầu',
                padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: AppDimensions.spaceXSmall),
              // Previous page
              IconButton(
                onPressed: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
                icon: const Icon(Icons.chevron_left, size: AppDimensions.iconMedium),
                color: AppColors.primary,
                disabledColor: AppColors.textHint,
                tooltip: 'Trang trước',
                padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: AppDimensions.marginSmall),
              // Page numbers
              ..._buildPageNumbers(),
              const SizedBox(width: AppDimensions.marginSmall),
              // Next page
              IconButton(
                onPressed: currentPage < totalPages ? () => onPageChanged(currentPage + 1) : null,
                icon: const Icon(Icons.chevron_right, size: AppDimensions.iconMedium),
                color: AppColors.primary,
                disabledColor: AppColors.textHint,
                tooltip: 'Trang sau',
                padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: AppDimensions.spaceXSmall),
              // Last page
              IconButton(
                onPressed: currentPage < totalPages ? () => onPageChanged(totalPages) : null,
                icon: const Icon(Icons.last_page, size: AppDimensions.iconMedium),
                color: AppColors.primary,
                disabledColor: AppColors.textHint,
                tooltip: 'Trang cuối',
                padding: const EdgeInsets.all(AppDimensions.paddingXSmall),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPageNumbers() {
    final List<Widget> pages = [];
    const maxVisiblePages = 5;
    
    int startPage = (currentPage - maxVisiblePages ~/ 2).clamp(1, totalPages);
    int endPage = (startPage + maxVisiblePages - 1).clamp(1, totalPages);
    
    if (endPage - startPage < maxVisiblePages - 1) {
      startPage = (endPage - maxVisiblePages + 1).clamp(1, totalPages);
    }

    for (int i = startPage; i <= endPage; i++) {
      pages.add(_buildPageButton(i));
    }

    return pages;
  }

  Widget _buildPageButton(int page) {
    final isSelected = page == currentPage;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: isSelected ? null : () => onPageChanged(page),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        child: Container(
          width: AppDimensions.iconLarge,
          height: AppDimensions.iconLarge,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            border: isSelected ? null : Border.all(color: AppColors.borderLight),
          ),
          child: Text(
            page.toString(),
            style: AppTextStyles.body2.copyWith(
              color: isSelected ? AppColors.textWhite : AppColors.textPrimary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

