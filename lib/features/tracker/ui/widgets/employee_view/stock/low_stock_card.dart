import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/stock/side_card.dart';

class LowStockCard extends StatelessWidget {
  const LowStockCard({
    super.key,
    required this.product,
    required this.qty,
    required this.expected,
    required this.isAr,
    required this.l10n,
  });

  final Product product;
  final double qty;
  final double expected;
  final bool isAr;
  final TrackerL10n l10n;

  @override
  Widget build(BuildContext context) {
    final pct = expected <= 0 ? 0.0 : (qty / expected).clamp(0.0, 1.0);
    final tone = pct <= 0.12 ? TrackerColors.danger : TrackerColors.warning;
    return SideCard(
      accent: tone,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.label(isAr),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${l10n.skuNo}: ${product.sku}',
                        style: TextStyle(
                          fontSize: 12,
                          color: TrackerColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Text.rich(
                  TextSpan(
                    text: AppFormat.qty(qty),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: tone,
                    ),
                    children: [
                      TextSpan(
                        text: ' ${l10n.remainingQty}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: TrackerColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  l10n.stockLevel,
                  style: TextStyle(
                    fontSize: 12,
                    color: TrackerColors.textMuted,
                  ),
                ),
                const Spacer(),
                Text(
                  '${(pct * 100).round()}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: TrackerColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 8,
                backgroundColor: TrackerColors.border,
                color: tone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
