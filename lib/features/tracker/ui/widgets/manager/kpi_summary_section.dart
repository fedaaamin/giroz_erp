import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_kpi_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_summary_row.dart';

/// Team-wide KPI tiles and money totals.
class KpiSummarySection extends StatelessWidget {
  const KpiSummarySection({super.key, required this.kpis});

  final KpiSnapshot kpis;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ManagerKpiTile(
                label: l10n.coverage,
                value: '${kpis.coveragePct.toStringAsFixed(0)}%',
                icon: Icons.pie_chart,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ManagerKpiTile(
                label: l10n.visits,
                value: '${kpis.visitsDone}/${kpis.visitsTotal}',
                icon: Icons.storefront,
                color: AppColors.accentGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ManagerKpiTile(
                label: l10n.invoices,
                value: '${kpis.invoiceCount}',
                icon: Icons.receipt_long,
                color: AppColors.secondaryBright,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ManagerKpiTile(
                label: l10n.approvals,
                value: '${kpis.pendingApprovals}',
                icon: Icons.inbox,
                color: AppColors.accentAmber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ManagerCard(
          child: Column(
            children: [
              ManagerSummaryRow(
                label: l10n.invoices,
                value: Money.format(kpis.invoiceTotal),
              ),
              const Divider(),
              ManagerSummaryRow(
                label: l10n.collections,
                value: Money.format(kpis.collectionTotal),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
