import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_sheet_state.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';

Future<SalesOrder?> showAddSalesOrderSheet(
  BuildContext context, {
  SalesOrder? initial,
}) {
  return showModalBottomSheet<SalesOrder>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => AddSalesOrderSheet(initial: initial),
  );
}

class AddSalesOrderSheet extends StatefulWidget {
  const AddSalesOrderSheet({super.key, this.initial});

  final SalesOrder? initial;

  @override
  State<AddSalesOrderSheet> createState() => AddSalesOrderSheetState();
}
