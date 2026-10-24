import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/details/sales_details_field_deco.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/line_item/return_line_item_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';

class ReturnDetailsLines extends StatelessWidget {
  const ReturnDetailsLines({
    super.key,
    required this.salesReturn,
    required this.showAllItems,
    required this.onToggleItems,
    this.onEditItem,
    this.onDeleteItem,
  });

  final SalesReturn salesReturn;
  final bool showAllItems;
  final VoidCallback onToggleItems;
  final ValueChanged<ReturnLineItem>? onEditItem;
  final ValueChanged<ReturnLineItem>? onDeleteItem;

  static const int collapsedItemCount = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = salesReturn.lineItems;
    final visibleCount = (!showAllItems && items.length > collapsedItemCount)
        ? collapsedItemCount
        : items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SalesDetailsSectionLabel(
                '${l10n.lineItems} (${items.length})',
              ),
            ),
            if (items.length > collapsedItemCount)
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
                child: Text(showAllItems ? l10n.showLess : l10n.viewAll),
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
          for (var index = 0; index < visibleCount; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ReturnLineItemCard(
                index: index + 1,
                item: items[index],
                onEdit: _editFor(items[index]),
                onDelete: _deleteFor(items[index]),
              ),
            ),
      ],
    );
  }

  VoidCallback? _editFor(ReturnLineItem item) {
    final onEditItem = this.onEditItem;
    if (!salesReturn.canEditItems || item.id.isEmpty || onEditItem == null) {
      return null;
    }
    return () => onEditItem(item);
  }

  VoidCallback? _deleteFor(ReturnLineItem item) {
    final onDeleteItem = this.onDeleteItem;
    if (!salesReturn.canEditItems || item.id.isEmpty || onDeleteItem == null) {
      return null;
    }
    return () => onDeleteItem(item);
  }
}
