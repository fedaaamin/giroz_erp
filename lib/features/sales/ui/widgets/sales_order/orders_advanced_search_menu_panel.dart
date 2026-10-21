import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_menu_row.dart';

class OrdersAdvancedSearchMenuPanel<T> extends StatelessWidget {
  const OrdersAdvancedSearchMenuPanel({
    super.key,
    required this.items,
    required this.selected,
    required this.width,
    required this.maxHeight,
    required this.fieldHeight,
    required this.onSelect,
  });

  final List<DropdownMenuItem<T>> items;
  final T selected;
  final double width;
  final double maxHeight;
  final double fieldHeight;
  final ValueChanged<T?> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 8,
      color: scheme.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight, minWidth: width),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            for (final item in items)
              OrdersAdvancedSearchMenuRow<T>(
                item: item,
                selected: item.value == selected,
                width: width,
                fieldHeight: fieldHeight,
                onTap: () => onSelect(item.value),
              ),
          ],
        ),
      ),
    );
  }
}
