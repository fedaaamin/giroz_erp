import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_card_actions_state.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';

class SalesOrderCardActions extends StatefulWidget {
  const SalesOrderCardActions({
    super.key,
    required this.order,
    this.onConfirm,
  });

  final SalesOrder order;
  final Future<void> Function()? onConfirm;

  @override
  State<SalesOrderCardActions> createState() => SalesOrderCardActionsState();
}
