import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/sales_entered_quantity_text.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_cell.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/line_item/quotation_line_item_saved_fields.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/line_item/quotation_line_item_totals.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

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
  State<QuotationLineItemCard> createState() => _QuotationLineItemCardState();
}

class _QuotationLineItemCardState extends State<QuotationLineItemCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final money = NumberFormat('#,##0.00');
    final item = widget.item;
    final notes = item.description?.trim();
    final total = item.displayTotal;
    final quantityText = salesOrderLineQuantityText(item);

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
                Row(
                  children: [
                    Text(
                      '${widget.index}.',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: _expanded ? 3 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? scheme.onSurface
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SalesEnteredQuantityText(
                        item: item,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      '${money.format(total)} ${widget.currency}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
                if (_expanded) ...[
                  if (notes != null && notes.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      notes,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: QuotationDetailsFieldCell(
                          icon: Icons.inventory_2_outlined,
                          label: l10n.quantity,
                          value: quantityText.combined,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 36,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        color: scheme.outlineVariant.withValues(alpha: 0.35),
                      ),
                      Expanded(
                        child: QuotationDetailsFieldCell(
                          icon: Icons.sell_outlined,
                          label: l10n.unitPrice,
                          value:
                              '${money.format(item.unitPrice)} ${widget.currency}',
                        ),
                      ),
                    ],
                  ),
                  QuotationLineItemSavedFields(item: item),
                  const SizedBox(height: 12),
                  QuotationLineItemTotals(
                    item: item,
                    currency: widget.currency,
                    money: money,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
