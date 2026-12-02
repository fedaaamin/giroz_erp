import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_state.dart';
import 'package:giroz_erp/features/tracker/ui/manager_navigation.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_error_view.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/team_map_body.dart';

/// Live map of the supervisor's team. Tap a rep to open the rep detail.
class TeamMapPage extends StatelessWidget {
  const TeamMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TrackerTeamCubit>()..load(),
      child: BlocBuilder<TrackerTeamCubit, TrackerTeamState>(
        builder: (context, state) {
          if (state.isLoading && state.positions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == TrackerLoadStatus.failure &&
              state.positions.isEmpty) {
            return ManagerErrorView(
              message: state.errorMessage ?? '',
              onRetry: () => context.read<TrackerTeamCubit>().load(),
            );
          }

          return Stack(
            children: [
              TeamMapBody(
                positions: state.positions,
                onRepTap: (userId) => openRepDetail(context, userId),
              ),
              if (state.isLoading)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(minHeight: 2),
                ),
            ],
          );
        },
      ),
    );
  }
}
