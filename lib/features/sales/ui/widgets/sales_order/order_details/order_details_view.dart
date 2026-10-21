import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_view_state.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';

class OrderDetailsView extends StatefulWidget {
  const OrderDetailsView({
    super.key,
    required this.order,
    this.onHome,
    this.onOrderUpdated,
  });

  final SalesOrder order;
  final VoidCallback? onHome;
  final ValueChanged<SalesOrder>? onOrderUpdated;

  @override
  State<OrderDetailsView> createState() => OrderDetailsViewState();
}
