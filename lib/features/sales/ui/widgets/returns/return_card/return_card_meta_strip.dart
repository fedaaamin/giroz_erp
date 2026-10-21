import 'package:flutter/material.dart';
import 'package:giroz_erp/core/helpers/date_formatter.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_card_meta.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_meta_cell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnCardMetaStrip extends StatelessWidget {
  const ReturnCardMetaStrip({
    super.key,
    required this.returnDate,
    required this.amount,
  });

  final DateTime returnDate;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
            : const Color(0xFFF1F5FB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: SalesOrderMetaCell(
              icon: Icons.calendar_today_outlined,
              label: l10n.returnDate,
              value: AppDateFormatter.short(returnDate, locale: locale),
            ),
          ),
          SalesOrderMetaDivider(isDark: isDark),
          Expanded(
            child: SalesOrderMetaCell(
              icon: Icons.payments_outlined,
              label: l10n.totalAmount,
              value: amount,
              emphasize: true,
            ),
          ),
        ],
      ),
    );
  }
}
