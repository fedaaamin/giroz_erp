import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class OrderDetailsMoneySection extends StatelessWidget {
  const OrderDetailsMoneySection({
    super.key,
    required this.order,
    required this.money,
  });

  final SalesOrder order;
  final NumberFormat money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = order.currency;
    final total = order.amount;
    final subtotal = order.subtotal;
    final taxAmount = order.taxAmountValue;
    final shipping = order.shippingFee;

    final lines = <(String, String)>[
      if (subtotal != 0)
        (l10n.subtotal, '${money.format(subtotal)} $currency'),
      if (taxAmount != 0)
        (l10n.taxAmount, '${money.format(taxAmount)} $currency'),
      if (order.deductionTax != 0)
        (
          l10n.deductionAmount,
          '${money.format(order.deductionTax)} $currency',
        ),
      if (shipping != 0)
        (l10n.shipping, '${money.format(shipping)} $currency'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
            const Spacer(),
            Text(
              '${money.format(total)} ',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
              ),
              maxLines: 1,
            ),
            Expanded(
              child: Text(
                currency,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
                maxLines: 1,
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
