import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/tracker_task_change_listener.dart';
import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/load_out_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/assign_task_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/customer_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/journey_summary_bar.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/supervisor_task_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

class JourneyPage extends StatelessWidget {
  const JourneyPage({super.key});

  /// Silent refresh when the supervisor changes tasks or the itinerary.
  void _refreshSession(BuildContext context) {
    final cubit = context.read<TrackerSessionCubit>();
    cubit.syncToday();
    cubit.refreshActiveVisit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final master = session.master;
    final isAr = l10n.isAr;

    if (master == null) {
      return const Center(child: CircularProgressIndicator());
    }

    var stops = [...master.journey];
    if (session.sortNearest) {
      stops.sort(
        (a, b) => master
            .customer(a.customerId)
            .distanceKm
            .compareTo(master.customer(b.customerId).distanceKm),
      );
    } else {
      stops.sort((a, b) => a.sequence.compareTo(b.sequence));
    }
    // Pin highest outstanding (open) customer to top of itinerary.
    String? topOutstandingId;
    var maxBal = 0.0;
    for (final s in stops) {
      if (s.status == VisitStatus.completed) continue;
      final bal = master.customer(s.customerId).balance;
      if (bal > maxBal) {
        maxBal = bal;
        topOutstandingId = s.customerId;
      }
    }
    if (topOutstandingId != null && maxBal > 0) {
      final top = stops.where((s) => s.customerId == topOutstandingId).toList();
      final rest = stops
          .where((s) => s.customerId != topOutstandingId)
          .toList();
      stops = [...top, ...rest];
    }
    final done = stops.where((s) => s.status == VisitStatus.completed).length;
    final shift = session.shift;
    final assigned = context.watch<TrackerTasksCubit>().state.tasks;
    final journeyCustomerIds = {for (final stop in stops) stop.customerId};
    // Open tasks for customer cards on the itinerary.
    final openTasks = assigned.where((t) => !t.done).toList();
    final taskByCustomer = <String, List<AssignedTask>>{};
    for (final t in openTasks) {
      final cid = t.customerId;
      if (cid == null || cid.isEmpty) continue;
      taskByCustomer.putIfAbsent(cid, () => []).add(t);
    }
    // Top list: only tasks not already shown on a journey customer card.
    final pendingTasks = openTasks.where((t) {
      if (t.fromItinerary) return false;
      final cid = t.customerId;
      if (cid == null || cid.isEmpty) return true;
      return !journeyCustomerIds.contains(cid);
    }).toList();

    return TrackerTaskChangeListener(
      onChanged: () => _refreshSession(context),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: JourneySummaryBar(
              syncedAt: master.syncedAt,
              visitsLabel: '$done/${stops.length}',
              tasksLabel: '${pendingTasks.length}',
              safeLabel: Money.format(shift?.cashInHand ?? 0),
              l10n: l10n,
              onSync: () => context.read<TrackerSessionCubit>().syncToday(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  if (!master.load.confirmed) ...[
                    TrackerCard(
                      onTap: () =>
                          TrackerNavigator.push(context, const LoadOutPage()),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_shipping_rounded,
                            color: TrackerColors.warning,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.mustLoadFirst,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: TrackerColors.text,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: TrackerColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.journey,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: TrackerColors.text,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.addTaskForMyself,
                        onPressed: () => TrackerNavigator.push(
                          context,
                          const AssignTaskPage(selfAssign: true),
                        ),
                        icon: const Icon(
                          Icons.add_task_rounded,
                          color: AppColors.secondary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.read<TrackerSessionCubit>().toggleSort(),
                        icon: Icon(
                          session.sortNearest
                              ? Icons.sort_rounded
                              : Icons.near_me_rounded,
                          size: 18,
                        ),
                        label: Text(
                          session.sortNearest
                              ? l10n.sortSequence
                              : l10n.sortNearest,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (pendingTasks.isNotEmpty)
            SliverList.builder(
              itemCount: pendingTasks.length,
              itemBuilder: (context, i) {
                final task = pendingTasks[i];
                Customer? customer;
                if (task.customerId != null) {
                  customer = master.customerOrNull(task.customerId!);
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: SupervisorTaskTile(
                    task: task,
                    customer: customer,
                    l10n: l10n,
                    isAr: isAr,
                  ),
                );
              },
            ),
          if (stops.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: TrackerCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.route_outlined,
                        color: TrackerColors.textMuted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.noSupervisorRouteYet,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverList.builder(
              itemCount: stops.length,
              itemBuilder: (context, i) {
                final stop = stops[i];
                final c = master.customer(stop.customerId);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: CustomerTile(
                    customer: c,
                    stop: stop,
                    l10n: l10n,
                    isAr: isAr,
                    assignedTasks: taskByCustomer[c.id] ?? const [],
                    topOutstanding: topOutstandingId == c.id && maxBal > 0,
                  ),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
