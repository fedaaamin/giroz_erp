import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_details_field_deco.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_notes_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_customer_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_dates_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_meta_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_money_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_line_item_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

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

  static const int _collapsedItemCount = 3;

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = order.lineItems;
    final visibleCount = (!showAllItems && items.length > _collapsedItemCount)
        ? _collapsedItemCount
        : items.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        OrderDetailsHeader(order: order),
        const SizedBox(height: 12),
        OrderDetailsDatesRow(order: order),
        const SizedBox(height: 16),
        OrderDetailsCustomerSection(order: order),
        const SizedBox(height: 14),
        OrderDetailsMetaSection(
          order: order,
          currencyLabel: order.currency,
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: SalesDetailsSectionLabel(
                '${l10n.lineItems} (${items.length})',
              ),
            ),
            if (items.length > _collapsedItemCount)
              TextButton(
                onPressed: onToggleItems,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                child: Text(
                  showAllItems ? l10n.showLess : l10n.viewAll,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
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
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrderLineItemCard(
                index: index + 1,
                item: items[index],
                currency: order.currency,
              ),
            );
          }),
        if (_hasText(order.notes)) ...[
          const SizedBox(height: 10),
          SalesDetailsSectionLabel(l10n.additionalNotes),
          const SizedBox(height: 10),
          QuotationDetailsNotesCard(notes: order.notes!),
        ],
        const SizedBox(height: 14),
        OrderDetailsMoneyCard(order: order),
      ],
    );
  }
}
