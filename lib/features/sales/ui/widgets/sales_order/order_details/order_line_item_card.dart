import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_line_item_card.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';

class OrderLineItemCard extends StatelessWidget {
  const OrderLineItemCard({
    super.key,
    required this.index,
    required this.item,
    this.currency = 'EGP',
  });

  final int index;
  final SalesOrderLineItem item;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return QuotationLineItemCard(
      index: index,
      item: item,
      currency: currency,
    );
  }
}
