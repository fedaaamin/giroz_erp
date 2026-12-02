import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_state.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_state.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_empty_state.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_error_view.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_detail_body.dart';

/// Loading, error, empty or loaded body of the rep detail screen.
class RepDetailContent extends StatelessWidget {
  const RepDetailContent({
    super.key,
    required this.userId,
    required this.teamState,
    required this.rep,
    required this.onReload,
    required this.onAddTask,
    required this.onOpenItinerary,
  });

  final String userId;
  final TrackerTeamState teamState;
  final RepDayStats? rep;
  final VoidCallback onReload;
  final VoidCallback onAddTask;
  final VoidCallback onOpenItinerary;

  @override
  Widget build(BuildContext context) {
    final selectedRep = rep;
    if (teamState.kpis == null) {
      if (teamState.status != TrackerLoadStatus.failure) {
        return const Center(child: CircularProgressIndicator());
      }
      return ManagerErrorView(
        message: teamState.errorMessage ?? '',
        onRetry: onReload,
      );
    }
    if (selectedRep == null) {
      return ManagerEmptyState(
        icon: Icons.person_off,
        title: TrackerL10n.of(context).salesmanDetails,
      );
    }
    return BlocBuilder<TrackerTasksCubit, TrackerTasksState>(
      builder: (context, tasksState) => RepDetailBody(
        rep: selectedRep,
        position: teamState.positions
            .where((item) => item.userId == userId)
            .firstOrNull,
        tasks: tasksState.tasks,
        journeyStopCount: tasksState.journey.length,
        onAddTask: onAddTask,
        onOpenItinerary: onOpenItinerary,
      ),
    );
  }
}
