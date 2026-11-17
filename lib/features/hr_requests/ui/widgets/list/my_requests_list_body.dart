import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/load_more_scroll_mixin.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_request_list_card.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_list_error_panel.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyRequestsListBody extends StatefulWidget {
  const MyRequestsListBody({
    super.key,
    required this.onOpenDetails,
    this.category = HrRequestCategory.leave,
  });

  final void Function(EmployeeRequest item) onOpenDetails;
  final HrRequestCategory category;

  @override
  State<MyRequestsListBody> createState() => _MyRequestsListBodyState();
}

class _MyRequestsListBodyState extends State<MyRequestsListBody>
    with LoadMoreScrollMixin<MyRequestsListBody> {
  @override
  bool get canLoadMore {
    final state = context.read<MyRequestsCubit>().state;
    return !state.isLoading && !state.loadingMore && state.hasNextPage;
  }

  @override
  void loadMore() => context.read<MyRequestsCubit>().loadMore();
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<MyRequestsCubit, MyRequestsState>(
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
        final cubit = context.read<MyRequestsCubit>();
        final leaveIds = leaveTypeIdsFrom(state.requestTypes);
        final visible = filterByCategory(
          items: state.items,
          category: widget.category,
          leaveTypeIds: leaveIds,
        );

        if (state.isLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.hasError && state.items.isEmpty) {
          return MyRequestsListErrorPanel(
            message: state.errorMessage ?? l10n.errorGeneric,
            onRetry: cubit.load,
          );
        }

        return NotificationListener<ScrollNotification>(
          onNotification: onScrollNotification,
          child: AppPullRefresh(
            onRefresh: cubit.load,
            refreshing: state.isLoading && state.items.isEmpty,
            child: ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: [
                if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 48),
                    child: Center(child: Text(l10n.noResults)),
                  )
                else ...[
                  for (var i = 0; i < visible.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    MyRequestListCard(
                      request: visible[i],
                      onDetails: () => widget.onOpenDetails(visible[i]),
                    ),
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
