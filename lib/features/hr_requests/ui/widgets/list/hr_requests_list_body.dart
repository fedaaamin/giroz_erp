import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_stats_row.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_team_request_card_slot.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/load_more_scroll_mixin.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_list_error_panel.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrRequestsListBody extends StatefulWidget {
  const HrRequestsListBody({
    super.key,
    this.category = HrRequestCategory.leave,
  });

  final HrRequestCategory category;

  @override
  State<HrRequestsListBody> createState() => _HrRequestsListBodyState();
}

class _HrRequestsListBodyState extends State<HrRequestsListBody>
    with LoadMoreScrollMixin<HrRequestsListBody> {
  @override
  bool get canLoadMore {
    final state = context.read<TeamRequestsCubit>().state;
    return !state.isLoading && !state.loadingMore && state.hasNextPage;
  }

  @override
  void loadMore() => context.read<TeamRequestsCubit>().loadMore();
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocConsumer<TeamRequestsCubit, TeamRequestsState>(
      listenWhen: (p, n) =>
          p.items.length != n.items.length ||
          p.loadingMore != n.loadingMore ||
          p.hasNextPage != n.hasNextPage,
      listener: (context, state) => onListChanged(
        itemCount: state.items.length,
        loadingMore: state.loadingMore,
        hasNextPage: state.hasNextPage,
      ),
      builder: (context, state) {
        final loading = state.status == TeamRequestsStatus.loading;
        final failed = state.status == TeamRequestsStatus.failure;
        final leaveIds = leaveTypeIdsFrom(state.requestTypes);
        final visible = filterByCategory(
          items: state.items,
          category: widget.category,
          leaveTypeIds: leaveIds,
        );
        final showStats = widget.category == HrRequestCategory.leave;

        return NotificationListener<ScrollNotification>(
          onNotification: onScrollNotification,
          child: AppPullRefresh(
            onRefresh: () => context.read<TeamRequestsCubit>().load(),
            refreshing: loading && state.items.isEmpty,
            child: ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: [
                if (showStats) ...[
                  HrRequestsStatsRow(pendingCount: state.pendingCount),
                  const SizedBox(height: 16),
                ],
                if (failed && state.errorMessage != null && state.items.isEmpty)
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
                        AppLocalizations.of(context).noRequestsFound,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  )
                else ...[
                  for (var i = 0; i < visible.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    HrTeamRequestCardSlot(request: visible[i]),
                  ],
                  if (state.loadingMore)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
