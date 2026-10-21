import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AddQuotationTotalsSummary extends StatelessWidget {
  const AddQuotationTotalsSummary({
    super.key,
    required this.items,
    required this.currency,
  });

  final List<SalesOrderLineItem> items;
  final String currency;

  double get _beforeDiscount {
    var total = 0.0;
    for (final item in items) {
      total += item.lineSubtotal;
    }
    return total;
  }

  double get _afterDiscount {
    var total = 0.0;
    for (final item in items) {
      total += item.total;
    }
    return total;
  }

  double get _taxAmount {
    var total = 0.0;
    for (final item in items) {
      total += item.taxAmount;
    }
    return total;
  }

  double get _deductionAmount {
    var total = 0.0;
    for (final item in items) {
      total += item.displayDeductionTax;
    }
    return total;
  }

  double get _afterTax => _afterDiscount + _taxAmount - _deductionAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final money = NumberFormat('#,##0.000');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.3)
            : const Color(0xFFE3E2E9).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          AddQuotationTotalRow(
            label: l10n.totalBeforeDiscount,
            value: money.format(_beforeDiscount),
          ),
          const SizedBox(height: 8),
          AddQuotationTotalRow(
            label: l10n.totalAfterDiscount,
            value: money.format(_afterDiscount),
          ),
          const SizedBox(height: 8),
          AddQuotationTotalRow(
            label: l10n.taxAmount,
            value: money.format(_taxAmount),
          ),
          const SizedBox(height: 8),
          AddQuotationTotalRow(
            label: l10n.deductionAmount,
            value: money.format(_deductionAmount),
          ),
          const Divider(height: 20),
          AddQuotationTotalRow(
            label: l10n.afterTax,
            value: money.format(_afterTax),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class AddQuotationTotalRow extends StatelessWidget {
  const AddQuotationTotalRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: emphasize ? 13 : 12,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
              color: emphasize
                  ? (isDark ? scheme.onSurface : AppColors.onSurface)
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasize ? 15 : 13,
            fontWeight: FontWeight.w800,
            color: isDark ? scheme.onSurface : AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}
