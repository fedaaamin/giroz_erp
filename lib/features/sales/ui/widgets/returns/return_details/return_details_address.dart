import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/details/sales_details_field_deco.dart';

class ReturnDetailsAddress extends StatelessWidget {
  const ReturnDetailsAddress({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SalesDetailsSectionLabel(label),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
