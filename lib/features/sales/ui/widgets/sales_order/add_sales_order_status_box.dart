import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddSalesOrderStatusBox extends StatelessWidget {
  const AddSalesOrderStatusBox({
    super.key,
    required this.label,
    required this.isDark,
  });

  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(l10n.status),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerLow
                : const Color(0xFFF4F3FA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
