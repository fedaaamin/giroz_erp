import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_line_item_edit_sheet_state.dart';
import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_line_item_edit.dart';

Future<ReturnLineItemEdit?> showReturnLineItemEditSheet(
  BuildContext context, {
  required ReturnLineItem item,
}) {
  return showModalBottomSheet<ReturnLineItemEdit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ReturnLineItemEditSheet(item: item),
  );
}

class ReturnLineItemEditSheet extends StatefulWidget {
  const ReturnLineItemEditSheet({super.key, required this.item});

  final ReturnLineItem item;

  @override
  State<ReturnLineItemEditSheet> createState() => ReturnLineItemEditSheetState();
}
