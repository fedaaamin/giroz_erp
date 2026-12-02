import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_tasks_state.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/supervisor_tasks_actions.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/supervisor_tasks_content.dart';

/// Tasks the supervisor assigned to the team, grouped by salesman.
class SupervisorTasksPage extends StatelessWidget {
  const SupervisorTasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TrackerTeamTasksCubit>()..load(),
      child: BlocBuilder<TrackerTeamTasksCubit, TrackerTeamTasksState>(
        builder: (context, state) {
          Future<void> reload() async {
            await context.read<TrackerTeamTasksCubit>().load();
          }

          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: SupervisorTasksActions(
              hasReps: state.reps.isNotEmpty,
              onChanged: () => reload(),
            ),
            body: AppPullRefresh(
              refreshing: state.isLoading,
              onRefresh: reload,
              child: SupervisorTasksContent(
                state: state,
                onReload: () => reload(),
              ),
            ),
          );
        },
      ),
    );
  }
}
