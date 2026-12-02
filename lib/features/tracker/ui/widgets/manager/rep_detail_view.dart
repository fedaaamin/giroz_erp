import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_state.dart';
import 'package:giroz_erp/features/tracker/ui/manager_navigation.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/force_logout_button.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_detail_actions.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_detail_content.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';

/// Scaffold of the rep detail screen. Needs team and tasks cubits above it.
class RepDetailView extends StatelessWidget {
  const RepDetailView({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return BlocBuilder<TrackerTeamCubit, TrackerTeamState>(
      builder: (context, teamState) {
        final rep = teamState.kpis?.reps
            .where((item) => item.userId == userId)
            .firstOrNull;
        return TrackerNestedScaffold(
          title: l10n.salesmanDetails,
          actions: [ForceLogoutButton(userId: userId)],
          floatingActionButton: RepDetailActions(
            userId: userId,
            hasItinerary: rep?.hasSupervisorItinerary ?? false,
            onChanged: () => _reload(context),
          ),
          body: RepDetailContent(
            userId: userId,
            teamState: teamState,
            rep: rep,
            onReload: () => _reload(context),
            onAddTask: () => _addTask(context),
            onOpenItinerary: () => _openItinerary(context),
          ),
        );
      },
    );
  }

  Future<void> _addTask(BuildContext context) async {
    await openAssignTask(context, userId: userId);
    if (context.mounted) _reload(context);
  }

  Future<void> _openItinerary(BuildContext context) async {
    await openBuildItinerary(context, userId: userId);
    if (context.mounted) _reload(context);
  }

  void _reload(BuildContext context) {
    context.read<TrackerTeamCubit>().load();
    context.read<TrackerTasksCubit>().load(userId);
  }
}
