import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_state.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/kpi_dashboard_body.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_error_view.dart';

/// Team KPIs for today plus a card per salesman.
class KpiDashboardPage extends StatelessWidget {
  const KpiDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TrackerTeamCubit>()..load(),
      child: BlocBuilder<TrackerTeamCubit, TrackerTeamState>(
        builder: (context, state) {
          Future<void> reload() => context.read<TrackerTeamCubit>().load();
          final kpis = state.kpis;
          if (kpis != null) {
            return AppPullRefresh(
              refreshing: state.isLoading,
              onRefresh: reload,
              child: KpiDashboardBody(kpis: kpis),
            );
          }
          if (state.status == TrackerLoadStatus.failure) {
            return ManagerErrorView(
              message: state.errorMessage ?? '',
              onRetry: () => reload(),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
