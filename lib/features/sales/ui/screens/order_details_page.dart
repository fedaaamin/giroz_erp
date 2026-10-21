import 'package:giroz_erp/features/sales/ui/screens/order_details_page_state.dart';
import 'package:flutter/material.dart';

class OrderDetailsPage extends StatefulWidget {
  const OrderDetailsPage({
    super.key,
    required this.orderId,
    this.onHome,
  });

  final String orderId;
  final VoidCallback? onHome;

  @override
  State<OrderDetailsPage> createState() => OrderDetailsPageState();
}
