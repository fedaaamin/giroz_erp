import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_bento_tile.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_customer_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_financial_summary.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_line_item_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_status_visual.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class OrderDetailsBody extends StatelessWidget {
  const OrderDetailsBody({
    super.key,
    required this.order,
    required this.showAllItems,
    required this.onToggleItems,
  });

  final SalesOrder order;
  final bool showAllItems;
  final VoidCallback onToggleItems;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat('#,##0.00');
    final status = OrderStatusVisual.fromStatus(order.status, isDark);
    final items = order.lineItems;
    final hasLines = items.isNotEmpty;
    final visibleCount =
        (!showAllItems && items.length > 3) ? 3 : items.length;
    final total = hasLines ? order.grandTotal : order.amount;
    final units = hasLines ? order.purchasedUnits : 0;
    final subtotal = hasLines ? order.itemsSubtotal : 0.0;
    final taxAmount = hasLines ? order.taxAmount : 0.0;
    final shipping = hasLines ? order.shippingFee : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.orderReference.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${order.number}',
                    style: const TextStyle(
                      fontSize: 24,
                      height: 32 / 24,
                      letterSpacing: -0.4,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: status.bg,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(status.icon, size: 16, color: status.fg),
                  const SizedBox(width: 4),
                  Text(
                    order.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: status.fg,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: [
            OrderBentoTile(
              icon: Icons.calendar_today_outlined,
              label: l10n.orderDate,
              value: AppDateFormatter.short(order.orderDate, locale: locale),
            ),
            OrderBentoTile(
              icon: Icons.payments_outlined,
              label: l10n.totalAmount,
              value: '${money.format(total)} ${order.currency}',
            ),
            OrderBentoTile(
              icon: Icons.shopping_bag_outlined,
              label: l10n.purchasedItems,
              value: l10n.unitsCount(units),
            ),
            OrderBentoTile(
              icon: Icons.person_search_outlined,
              label: l10n.salesPerson,
              value: order.salesRep ?? '—',
            ),
          ],
        ),
        const SizedBox(height: 16),
        OrderCustomerCard(order: order),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                '${l10n.lineItems} (${items.length})',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ),
            if (items.isNotEmpty)
              TextButton(
                onPressed: items.length <= 3 ? null : onToggleItems,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  disabledForegroundColor: AppColors.secondary,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                child: Text(
                  showAllItems && items.length > 3
                      ? l10n.showLess
                      : l10n.viewAll,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.noItemsAddedYet,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          )
        else
          ...List.generate(visibleCount, (index) {
            final item = items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OrderLineItemCard(index: index + 1, item: item),
            );
          }),
        const SizedBox(height: 12),
        OrderFinancialSummary(
          subtotal: subtotal,
          taxPercent: order.taxPercent,
          taxAmount: taxAmount,
          shipping: shipping,
          total: total,
          currency: order.currency,
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}
