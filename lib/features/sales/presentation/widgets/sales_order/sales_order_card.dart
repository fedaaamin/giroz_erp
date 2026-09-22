import 'package:flutter/material.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/order_deliver_action.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/sales_order_card_meta.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/sales_order_card_status.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/sales_order_card_title.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class SalesOrderCard extends StatelessWidget {
  const SalesOrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.onDeliver,
  });

  final SalesOrder order;
  final VoidCallback? onTap;
  final VoidCallback? onDeliver;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final displayTotal =
        order.lineItems.isEmpty ? order.amount : order.grandTotal;
    final amount = NumberFormat('#,##0.00').format(displayTotal);
    final status = salesOrderStatusStyle(order.status, isDark);
    const radius = 20.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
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
                                  salesRep: order.salesRep,
                                  customerName: order.customerName,
                                  quotationNumber: order.quotationNumber,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  SalesOrderStatusPill(
                                    style: status,
                                    label: order.status,
                                  ),
                                  if (onDeliver != null) ...[
                                    const SizedBox(height: 8),
                                    OrderDeliverAction(
                                      compact: true,
                                      onPressed: onDeliver!,
                                    ),
                                  ],
                                ],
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
                              children: [
                                Expanded(
                                  child: SalesOrderMetaCell(
                                    icon: Icons.business_outlined,
                                    label: l10n.customerName,
                                    value: order.customerName,
                                  ),
                                ),
                                SalesOrderMetaDivider(isDark: isDark),
                                Expanded(
                                  child: SalesOrderMetaCell(
                                    icon: Icons.calendar_today_outlined,
                                    label: l10n.orderDate,
                                    value: AppDateFormatter.short(
                                      order.orderDate,
                                      locale: locale,
                                    ),
                                  ),
                                ),
                                SalesOrderMetaDivider(isDark: isDark),
                                Expanded(
                                  child: SalesOrderMetaCell(
                                    icon: Icons.payments_outlined,
                                    label: l10n.totalAmount,
                                    value: amount,
                                    trailing: order.currency,
                                    alignEnd: true,
                                    emphasize: true,
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}
