import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/day_total_metric.dart';

class TotalsCard extends StatelessWidget {
  const TotalsCard({super.key, required this.master, required this.l10n});

  final MasterData master;
  final TrackerL10n l10n;

  @override
  Widget build(BuildContext context) {
    final prices = master.priceLists.first;
    final qty = master.load.lines.fold<double>(0, (a, l) => a + l.qtyExpected);
    final value = master.load.lines.fold<double>(
      0,
      (a, l) => a + l.qtyExpected * prices.priceOf(l.productId),
    );
    return Row(
      children: [
        DayTotalMetric(
          icon: Icons.inventory_2_outlined,
          value: '${master.load.lines.length} ${l10n.skus}',
          label: '${l10n.totalQty}: ${AppFormat.qty(qty)}',
        ),
        const SizedBox(width: 10),
        DayTotalMetric(
          icon: Icons.payments_outlined,
          value: Money.format(value),
          label: l10n.totalValue,
        ),
      ],
    );
  }
}
