import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_req_text.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_stats_row.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_team_request_card_slot.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_list_error_panel.dart';

class HrRequestsListBody extends StatelessWidget {
  const HrRequestsListBody({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<TeamRequestsCubit, TeamRequestsState>(
      builder: (context, state) {
        final loading = state.status == TeamRequestsStatus.loading;
        final failed = state.status == TeamRequestsStatus.failure;
        final visible = state.visibleItems;

        return AppPullRefresh(
          onRefresh: () => context.read<TeamRequestsCubit>().load(),
          refreshing: loading,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              HrRequestsStatsRow(pendingCount: state.pendingCount),
              const SizedBox(height: 16),
              if (failed && state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: MyRequestsListErrorPanel(
                    message: state.errorMessage!,
                    onRetry: () => context.read<TeamRequestsCubit>().load(),
                  ),
                )
              else if (loading && state.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Center(
                    child: Text(
                      hrReqText(context, 'No requests found'),
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  HrTeamRequestCardSlot(request: visible[i]),
                ],
            ],
          ),
        );
      },
    );
  }
}
