import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ReturnLineItemHeader extends StatelessWidget {
  const ReturnLineItemHeader({
    super.key,
    required this.index,
    required this.item,
    required this.expanded,
    this.onEdit,
    this.onDelete,
  });

  final int index;
  final ReturnLineItem item;
  final bool expanded;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Text(
          '$index.',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            item.name,
            maxLines: expanded ? 3 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
        ),
        if (onEdit != null)
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
        if (onDelete != null)
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 20),
          ),
        Icon(
          expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
          color: scheme.onSurfaceVariant,
        ),
      ],
    );
  }
}
