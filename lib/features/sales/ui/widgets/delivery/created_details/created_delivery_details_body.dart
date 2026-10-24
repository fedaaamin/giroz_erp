import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/details/sales_details_field_deco.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/created_details/created_delivery_customer.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/created_details/created_delivery_dates.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/created_details/created_delivery_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/line_item/quotation_line_item_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_notes_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreatedDeliveryDetailsBody extends StatefulWidget {
  const CreatedDeliveryDetailsBody({
    super.key,
    required this.delivery,
    this.onEditDeliveryDate,
  });

  final Delivery delivery;
  final VoidCallback? onEditDeliveryDate;

  @override
  State<CreatedDeliveryDetailsBody> createState() =>
      _CreatedDeliveryDetailsBodyState();
}

class _CreatedDeliveryDetailsBodyState
    extends State<CreatedDeliveryDetailsBody> {
  static const int _collapsedItemCount = 3;
  bool _showAllItems = false;

  Delivery get _delivery => widget.delivery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = _delivery.lineItems;
    final notes = _delivery.notes?.trim() ?? '';
    final visibleCount = (!_showAllItems && items.length > _collapsedItemCount)
        ? _collapsedItemCount
        : items.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        CreatedDeliveryHeader(delivery: _delivery),
        const SizedBox(height: 12),
        CreatedDeliveryDates(
          delivery: _delivery,
          onEditDeliveryDate: widget.onEditDeliveryDate,
        ),
        const SizedBox(height: 16),
        CreatedDeliveryCustomer(delivery: _delivery),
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
                onPressed: () => setState(() => _showAllItems = !_showAllItems),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                child: Text(_showAllItems ? l10n.showLess : l10n.viewAll),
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
          for (var index = 0; index < visibleCount; index++) ...[
            QuotationLineItemCard(
              index: index + 1,
              item: items[index],
              currency: _delivery.currency,
            ),
            const SizedBox(height: 10),
          ],
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 10),
          SalesDetailsSectionLabel(l10n.additionalNotes),
          const SizedBox(height: 10),
          QuotationDetailsNotesCard(notes: notes),
        ],
        // const SizedBox(height: 14),
        // QuotationDetailsPanelCard(
        //   child: Row(
        //     children: [
        //       Expanded(
        //         child: Text(
        //           l10n.totalAmount,
        //           style: const TextStyle(fontWeight: FontWeight.w700),
        //         ),
        //       ),
        //       Text(
        //         NumberFormat('#,##0.00').format(_delivery.totalAmount),
        //         style: const TextStyle(
        //           fontSize: 18,
        //           fontWeight: FontWeight.w800,
        //           color: AppColors.secondary,
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
      ],
    );
  }
}
