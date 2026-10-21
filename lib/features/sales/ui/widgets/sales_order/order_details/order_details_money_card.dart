import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_panel_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_details_money_section.dart';
import 'package:intl/intl.dart';

class OrderDetailsMoneyCard extends StatelessWidget {
  const OrderDetailsMoneyCard({super.key, required this.order});

  final SalesOrder order;

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat('#,##0.00');

    return QuotationDetailsPanelCard(
      child: OrderDetailsMoneySection(
        order: order,
        money: money,
      ),
    );
  }
}
