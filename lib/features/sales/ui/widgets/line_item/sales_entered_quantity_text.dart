import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';

class SalesEnteredQuantityText extends StatelessWidget {
  const SalesEnteredQuantityText({
    super.key,
    required this.item,
    this.style,
  });

  final SalesOrderLineItem item;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = salesOrderLineQuantityText(item);
    final storedStyle = (style ?? DefaultTextStyle.of(context).style).copyWith(
      fontSize: 12,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text.primary, style: style),
        if (text.stored.isNotEmpty) Text(text.stored, style: storedStyle),
      ],
    );
  }
}
