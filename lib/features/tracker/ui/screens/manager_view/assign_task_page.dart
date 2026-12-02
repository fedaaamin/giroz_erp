import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/assign_task_form.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';

/// Assign a task — supervisor hub or salesman self-assign.
class AssignTaskPage extends StatelessWidget {
  const AssignTaskPage({
    super.key,
    this.preselectedUserId,
    this.selfAssign = false,
  });

  final String? preselectedUserId;
  final bool selfAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TrackerTeamCubit>()..load()),
        BlocProvider(
          create: (_) =>
              TrackerCustomersCubit(repository: sl<TrackerRepo>())..load(),
        ),
        BlocProvider(create: (_) => sl<TrackerTasksCubit>()),
      ],
      child: TrackerNestedScaffold(
        title: selfAssign ? l10n.addTaskForMyself : l10n.addTask,
        body: AssignTaskForm(
          preselectedUserId: preselectedUserId,
          selfAssign: selfAssign,
        ),
      ),
    );
  }
}
