import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class QuotationLineItemDetailRow extends StatelessWidget {
  const QuotationLineItemDetailRow({
    super.key,
    required this.label,
    required this.value,
    required this.isFirst,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool isFirst;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(top: isFirst ? 0 : 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: emphasize ? 13 : 11,
                fontWeight: FontWeight.w800,
                color: emphasize
                    ? AppColors.secondary
                    : (isDark ? scheme.onSurface : AppColors.onSurface),
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
