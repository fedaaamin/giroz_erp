import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_line_item_card_state.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';

class QuotationLineItemCard extends StatefulWidget {
  const QuotationLineItemCard({
    super.key,
    required this.index,
    required this.item,
    required this.currency,
  });

  final int index;
  final SalesOrderLineItem item;
  final String currency;

  @override
  State<QuotationLineItemCard> createState() => QuotationLineItemCardState();
}
