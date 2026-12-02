import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Table: item name, qty (with unit), amount. Used on invoice, collection, replacement.
class TrackerInvoiceLinesTable extends StatelessWidget {
  const TrackerInvoiceLinesTable({
    super.key,
    required this.l10n,
    required this.lines,
    required this.productLabel,
    this.dense = false,
  });

  final TrackerL10n l10n;
  final List<CartLine> lines;
  final String Function(String productId) productLabel;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final headerStyle = TextStyle(
      fontSize: dense ? 11 : 12,
      fontWeight: FontWeight.w800,
      color: TrackerColors.textMuted,
    );
    final cellStyle = TextStyle(
      fontSize: dense ? 12 : 13,
      fontWeight: FontWeight.w600,
      color: TrackerColors.text,
    );
    return Column(
      children: [
        _buildHeaderRow(headerStyle),
        for (var index = 0; index < lines.length; index++) ...[
          if (index > 0)
            Divider(height: dense ? 10 : 14, color: TrackerColors.border),
          _buildLineRow(lines[index], cellStyle),
        ],
      ],
    );
  }

  Widget _buildHeaderRow(TextStyle headerStyle) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: dense ? 6 : 8, horizontal: 4),
      decoration: BoxDecoration(
        color: TrackerColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text(l10n.colItemName, style: headerStyle)),
          Expanded(
            flex: 3,
            child: Text(
              l10n.colQty,
              textAlign: TextAlign.center,
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              l10n.colAmount,
              textAlign: TextAlign.end,
              style: headerStyle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineRow(CartLine line, TextStyle cellStyle) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: dense ? 4 : 6, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              productLabel(line.productId),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: cellStyle.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              l10n.qtyWithUnit(AppFormat.qty(line.qtyBase)),
              textAlign: TextAlign.center,
              style: cellStyle.copyWith(color: TrackerColors.textMuted),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              Money.format(line.lineTotal),
              textAlign: TextAlign.end,
              style: cellStyle.copyWith(
                fontWeight: FontWeight.w800,
                color: TrackerColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
