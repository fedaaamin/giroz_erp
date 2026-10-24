import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import 'order_money_row.dart';

class OrderFinancialSummary extends StatelessWidget {
  const OrderFinancialSummary({
    super.key,
    required this.subtotal,
    required this.taxPercent,
    required this.taxAmount,
    required this.shipping,
    required this.total,
    required this.currency,
  });

  final double subtotal;
  final double taxPercent;
  final double taxAmount;
  final double shipping;
  final double total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final money = NumberFormat('#,##0.00');

    return Container(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(height: 4, color: AppColors.secondary),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                OrderMoneyRow(
                  label: l10n.subtotal,
                  value: money.format(subtotal),
                ),
                const SizedBox(height: 8),
                OrderMoneyRow(
                  label: l10n.taxWithPercent(taxPercent.toStringAsFixed(0)),
                  value: money.format(taxAmount),
                ),
                const SizedBox(height: 8),
                OrderMoneyRow(
                  label: l10n.shipping,
                  value: money.format(shipping),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.totalAmount,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? scheme.onSurface
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          money.format(total),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.secondary,
                          ),
                        ),
                        Text(
                          currency.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: scheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
