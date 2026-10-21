import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/order_advanced_filters.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_sheet_state.dart';

Future<OrdersAdvancedFilters?> showOrdersAdvancedSearchSheet({
  required BuildContext context,
  required OrdersAdvancedFilters initial,
}) {
  return showModalBottomSheet<OrdersAdvancedFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (context) => OrdersAdvancedSearchSheet(initial: initial),
  );
}

class OrdersAdvancedSearchSheet extends StatefulWidget {
  const OrdersAdvancedSearchSheet({super.key, required this.initial});

  final OrdersAdvancedFilters initial;

  @override
  State<OrdersAdvancedSearchSheet> createState() =>
      OrdersAdvancedSearchSheetState();
}
