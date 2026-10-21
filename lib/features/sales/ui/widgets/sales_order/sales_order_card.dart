import 'package:flutter/material.dart';
import 'package:giroz_erp/core/helpers/date_formatter.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card_actions.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card_meta.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card_status.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card_title.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class SalesOrderCard extends StatelessWidget {
  const SalesOrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.onConfirm,
  });

  final SalesOrder order;
  final VoidCallback? onTap;
  final Future<void> Function()? onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final displayTotal = order.amount;
    final amount = NumberFormat('#,##0.00').format(displayTotal);
    final status = salesOrderStatusStyle(order.status, isDark);
    final showActions =
        (order.canConfirm && onConfirm != null) || order.canCreateDelivery;
    const radius = 20.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [scheme.surfaceContainerHigh, scheme.surface]
                : [Colors.white, const Color(0xFFF7FAFF)],
          ),
          border: Border.all(
            color: status.accent.withValues(alpha: isDark ? 0.35 : 0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: status.accent.withValues(alpha: isDark ? 0.12 : 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        status.accent,
                        status.accent.withValues(alpha: 0.45),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: SalesOrderCardTitle(
                                number: order.number,
                                customerName: order.customerName,
                                quotationNumber: order.quotationNumber,
                              ),
                            ),
                            const SizedBox(width: 8),
                            SalesOrderStatusPill(
                              style: status,
                              label: order.status,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? scheme.surfaceContainerHighest
                                    .withValues(alpha: 0.45)
                                : const Color(0xFFF1F5FB),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              SalesOrderMetaCell(
                                icon: Icons.calendar_today_outlined,
                                label: l10n.orderDate,
                                value: AppDateFormatter.short(
                                  order.orderDate,
                                  locale: locale,
                                ),
                              ),

                              SalesOrderMetaDivider(isDark: isDark),
                              Expanded(
                                child: SalesOrderMetaCell(
                                  icon: Icons.payments_outlined,
                                  label: l10n.totalAmount,
                                  value: amount,
                                  trailing: order.currency,
                                  // alignEnd: true,
                                  emphasize: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (showActions)
                          SalesOrderCardActions(
                            order: order,
                            onConfirm: onConfirm,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
