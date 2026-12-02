import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/cart/qty_stepper.dart';

class CatalogCard extends StatelessWidget {
  const CatalogCard({
    super.key,
    required this.product,
    required this.price,
    required this.available,
    required this.expected,
    required this.qty,
    required this.promo,
    required this.isAr,
    required this.l10n,
    required this.onQty,
    this.onAdd,
    this.onDelete,
    this.lineTotal,
  });

  final Product product;
  final double price;
  final double available;
  final double expected;
  final num qty;
  final bool promo;
  final bool isAr;
  final TrackerL10n l10n;
  final ValueChanged<num> onQty;
  final VoidCallback? onAdd;
  final VoidCallback? onDelete;
  final double? lineTotal;

  @override
  Widget build(BuildContext context) {
    final pct = expected <= 0 ? 1.0 : (available / expected).clamp(0.0, 1.0);
    final low = available > 0 && (available <= 10 || pct <= 0.25);
    final tone = low ? TrackerColors.warning : TrackerColors.primary;
    return Material(
      color: TrackerColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: TrackerColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(color: tone, child: const SizedBox(width: 4)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (promo)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: TrackerColors.danger,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          l10n.promotions,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Container(
                    height: 88,
                    color: TrackerColors.primarySoft,
                    child: Icon(
                      Icons.inventory_2,
                      size: 48,
                      color: TrackerColors.primary.withValues(alpha: 0.45),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.sku,
                          style: TextStyle(
                            fontSize: 12,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                        Text(
                          product.label(isAr),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                Money.format(price),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: TrackerColors.primary,
                                ),
                              ),
                            ),
                            Icon(
                              low
                                  ? Icons.warning_amber_rounded
                                  : Icons.inventory_2,
                              size: 16,
                              color: tone,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                low
                                    ? l10n.lowStockOf(AppFormat.qty(available))
                                    : l10n.inStock(AppFormat.qty(available)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: tone,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: TrackerColors.border),
                      ),
                    ),
                    child: Row(
                      children: [
                        QtyStepper(qty: qty, onQty: onQty),
                        const SizedBox(width: 8),
                        if (onAdd != null)
                          Expanded(
                            child: FilledButton(
                              onPressed: onAdd,
                              style: FilledButton.styleFrom(
                                backgroundColor: TrackerColors.fill,
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.add_shopping_cart,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(l10n.addToCart),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (lineTotal != null)
                          Expanded(
                            child: Text(
                              Money.format(lineTotal!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: TrackerColors.primary,
                              ),
                            ),
                          ),
                        if (onDelete != null)
                          InkWell(
                            onTap: onDelete,
                            child: const SizedBox(
                              width: 36,
                              height: 40,
                              child: Icon(
                                Icons.delete_outline,
                                color: TrackerColors.danger,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
