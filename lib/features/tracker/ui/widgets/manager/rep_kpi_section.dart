import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_kpi_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_summary_row.dart';

/// KPI tiles, invoice total, safe balance and inventory for one rep.
class RepKpiSection extends StatelessWidget {
  const RepKpiSection({super.key, required this.rep});

  final RepDayStats rep;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ManagerKpiTile(
                label: l10n.visits,
                value: '${rep.visitsDone}/${rep.visitsTotal}',
                icon: Icons.storefront,
                color: TrackerColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ManagerKpiTile(
                label: l10n.coverage,
                value: '${rep.coveragePct.toStringAsFixed(0)}%',
                icon: Icons.pie_chart,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ManagerKpiTile(
                label: l10n.invoices,
                value: '${rep.invoiceCount}',
                icon: Icons.receipt_long,
                color: TrackerColors.accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ManagerKpiTile(
                label: l10n.collections,
                value: Money.format(rep.collectionTotal),
                icon: Icons.payments,
                color: TrackerColors.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ManagerCard(
          child: ManagerSummaryRow(
            label: l10n.invoices,
            value: Money.format(rep.invoiceTotal),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ManagerKpiTile(
                label: l10n.empSafe,
                value: Money.format(rep.safeBalance),
                icon: Icons.lock_outline,
                color: TrackerColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ManagerKpiTile(
                label: l10n.empInventory,
                value: AppFormat.qty(rep.inventoryQty),
                icon: Icons.inventory_2_outlined,
                color: TrackerColors.info,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n.safeFromInvoices,
          style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
        ),
      ],
    );
  }
}
