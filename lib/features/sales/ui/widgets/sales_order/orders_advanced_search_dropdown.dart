import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_dropdown_state.dart';

class OrdersAdvancedSearchDropdown<T> extends StatefulWidget {
  const OrdersAdvancedSearchDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.decoration,
  });

  final T value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final InputDecoration? decoration;

  @override
  State<OrdersAdvancedSearchDropdown<T>> createState() =>
      OrdersAdvancedSearchDropdownState<T>();
}
