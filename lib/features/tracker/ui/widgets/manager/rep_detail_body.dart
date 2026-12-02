import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_header_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_inventory_section.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_itinerary_banner.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_kpi_section.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_sold_section.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_tasks_section.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_visit_list_section.dart';

/// Everything the supervisor sees about one salesman today.
class RepDetailBody extends StatelessWidget {
  const RepDetailBody({
    super.key,
    required this.rep,
    required this.tasks,
    required this.journeyStopCount,
    required this.onAddTask,
    required this.onOpenItinerary,
    this.position,
  });

  final RepDayStats rep;
  final RepPosition? position;
  final List<AssignedTask> tasks;
  final int journeyStopCount;
  final VoidCallback onAddTask;
  final VoidCallback onOpenItinerary;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final hasItinerary = rep.hasSupervisorItinerary || journeyStopCount > 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 168),
      children: [
        RepHeaderCard(rep: rep, position: position),
        if (hasItinerary) ...[
          const SizedBox(height: 12),
          RepItineraryBanner(
            stopCount: rep.journeyStopCount > 0
                ? rep.journeyStopCount
                : journeyStopCount,
            builtBy: rep.itineraryBy,
            onTap: onOpenItinerary,
          ),
        ],
        const SizedBox(height: 12),
        RepKpiSection(rep: rep),
        const SizedBox(height: 12),
        RepInventorySection(inventory: rep.inventory),
        const SizedBox(height: 16),
        RepTasksSection(tasks: tasks, onAddTask: onAddTask),
        const SizedBox(height: 16),
        RepVisitListSection(
          title: l10n.completedVisits,
          customerNames: rep.completedVisits,
          icon: Icons.check_circle,
          iconColor: TrackerColors.success,
        ),
        const SizedBox(height: 12),
        RepVisitListSection(
          title: l10n.remainingVisits,
          customerNames: rep.pendingVisits,
          icon: Icons.schedule,
          iconColor: TrackerColors.warning,
        ),
        const SizedBox(height: 12),
        RepSoldSection(sold: rep.sold),
      ],
    );
  }
}
