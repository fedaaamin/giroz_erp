import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_empty_items.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_item_tile.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_totals_summary.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddQuotationItemsSection extends StatelessWidget {
  const AddQuotationItemsSection({
    super.key,
    required this.items,
    required this.currency,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<SalesOrderLineItem> items;
  final String currency;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.lineItems,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addItem.toUpperCase()),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.secondary,
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
        if (items.isEmpty)
          const SalesEmptyItems()
        else
          ...List.generate(items.length, (index) {
            return AddQuotationItemTile(
              item: items[index],
              onTap: () => onEdit(index),
              onDelete: () => onDelete(index),
            );
          }),
        const SizedBox(height: 12),
        AddQuotationTotalsSummary(items: items, currency: currency),
      ],
    );
  }
}
