import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_empty_items.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_item_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AddSalesOrderItemsSection extends StatelessWidget {
  const AddSalesOrderItemsSection({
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: SalesFormLabel(l10n.lineItems)),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: Text(l10n.addItem),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.secondary,
              ),
            ),
          ],
        ),
        if (items.isEmpty)
          const SalesEmptyItems()
        else ...[
          ...items.asMap().entries.map((entry) {
            return AddSalesOrderItemTile(
              item: entry.value,
              currency: currency,
              onTap: () => onEdit(entry.key),
              onDelete: () => onDelete(entry.key),
            );
          }),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              '${l10n.totalAmount}: ${NumberFormat('#,##0.00').format(items.fold<double>(0, (s, e) => s + e.total))} $currency',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
