import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_navigation.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/kpi_rep_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/kpi_summary_section.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Scrollable KPI dashboard: team totals, then one card per salesman.
class KpiDashboardBody extends StatelessWidget {
  const KpiDashboardBody({super.key, required this.kpis});

  final KpiSnapshot kpis;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        ManagerSectionTitle(l10n.teamTotal, fontSize: 18),
        const SizedBox(height: 12),
        KpiSummarySection(kpis: kpis),
        const SizedBox(height: 20),
        ManagerSectionTitle(l10n.salesmen, fontSize: 18),
        const SizedBox(height: 8),
        for (final rep in kpis.reps)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: KpiRepCard(
              rep: rep,
              onTap: () => openRepDetail(context, rep.userId),
              onItineraryTap: () =>
                  openBuildItinerary(context, userId: rep.userId),
            ),
          ),
      ],
    );
  }
}
