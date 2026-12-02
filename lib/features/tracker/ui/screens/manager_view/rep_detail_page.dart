import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/rep_detail_view.dart';

/// Supervisor drill-down for one salesman: KPIs, inventory, tasks, visits.
class RepDetailPage extends StatelessWidget {
  const RepDetailPage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<TrackerTeamCubit>()..load()),
        BlocProvider(create: (_) => sl<TrackerTasksCubit>()..load(userId)),
      ],
      child: RepDetailView(userId: userId),
    );
  }
}
