import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_status_style.dart';

class ReturnCardAccent extends StatelessWidget {
  const ReturnCardAccent({super.key, required this.status});

  final SalesOrderStatusStyle status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [status.accent, status.accent.withValues(alpha: 0.45)],
        ),
      ),
    );
  }
}
