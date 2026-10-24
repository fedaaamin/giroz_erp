import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/line_item/return_line_item_details.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/line_item/return_line_item_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/line_item/return_line_item_summary.dart';
import 'package:intl/intl.dart';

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
  State<ReturnLineItemCard> createState() => _ReturnLineItemCardState();
}

class _ReturnLineItemCardState extends State<ReturnLineItemCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final money = NumberFormat('#,##0.00');

    return Material(
      color: isDark ? scheme.surfaceContainerLow : Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReturnLineItemHeader(
                  index: widget.index,
                  item: widget.item,
                  expanded: _expanded,
                  onEdit: widget.onEdit,
                  onDelete: widget.onDelete,
                ),
                const SizedBox(height: 10),
                ReturnLineItemSummary(item: widget.item, money: money),
                if (_expanded)
                  ReturnLineItemDetails(item: widget.item, money: money),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
