import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class QuotationDetailsMoneySection extends StatelessWidget {
  const QuotationDetailsMoneySection({
    super.key,
    required this.quotation,
    required this.money,
  });

  final Quotation quotation;
  final NumberFormat money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = quotation.currency;
    final lines = <(String, String)>[
      if (quotation.subtotal != 0)
        (l10n.subtotal, '${money.format(quotation.subtotal)} $currency'),
      if (quotation.taxAmount != 0)
        (l10n.taxAmount, '${money.format(quotation.taxAmount)} $currency'),
      (
        l10n.deductionAmount,
        '${money.format(quotation.deductionTax)} $currency',
      ),
    ];

    return Column(
      children: [
        Row(
          children: [
            Text(
              l10n.totalAmount,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(
            width: 10,
          ),
            Expanded(
              child: Text(
                '${money.format(quotation.amount)} $currency',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        ),
        if (lines.isNotEmpty) ...[
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    lines[i].$1,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  lines[i].$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}
