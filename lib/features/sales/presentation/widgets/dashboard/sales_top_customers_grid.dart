import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_grid_customer_card.dart';
import 'package:intl/intl.dart';

class SalesTopCustomersGrid extends StatelessWidget {
  const SalesTopCustomersGrid({
    super.key,
    required this.customers,
    required this.moneyFmt,
    required this.onCustomerTap,
  });

  final List<SalesTopCustomer> customers;
  final NumberFormat moneyFmt;
  final ValueChanged<SalesTopCustomer> onCustomerTap;

  @override
  Widget build(BuildContext context) {
    final gridItems = customers.take(2).toList(growable: false);
    if (gridItems.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        for (var i = 0; i < gridItems.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: SalesGridCustomerCard(
              customer: gridItems[i],
              moneyFmt: moneyFmt,
              onTap: () => onCustomerTap(gridItems[i]),
            ),
          ),
        ],
      ],
    );
  }
}
