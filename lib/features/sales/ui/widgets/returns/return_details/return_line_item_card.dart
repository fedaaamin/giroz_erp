import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_line_item_card_state.dart';
import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';
import 'package:flutter/material.dart';

class ReturnLineItemCard extends StatefulWidget {
  const ReturnLineItemCard({
    super.key,
    required this.index,
    required this.item,
    this.onEdit,
    this.onDelete,
  });

  final int index;
  final ReturnLineItem item;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  State<ReturnLineItemCard> createState() => ReturnLineItemCardState();
}
