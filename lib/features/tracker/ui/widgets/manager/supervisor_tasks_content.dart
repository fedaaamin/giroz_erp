import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_tasks_state.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_error_view.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/supervisor_tasks_body.dart';

/// Loading, error or loaded view of the supervisor tasks screen.
class SupervisorTasksContent extends StatelessWidget {
  const SupervisorTasksContent({
    super.key,
    required this.state,
    required this.onReload,
  });

  final TrackerTeamTasksState state;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    if (state.status == TrackerLoadStatus.failure) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.5,
            child: ManagerErrorView(
              message: state.errorMessage ?? '',
              onRetry: onReload,
            ),
          ),
        ],
      );
    }
    if (state.isLoading || state.status == TrackerLoadStatus.initial) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 240, child: Center(child: CircularProgressIndicator())),
        ],
      );
    }
    return SupervisorTasksBody(state: state, onChanged: onReload);
  }
}
