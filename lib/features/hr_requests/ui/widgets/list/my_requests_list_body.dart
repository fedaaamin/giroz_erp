import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_request_list_card.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_filters_card.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_list_empty_hint.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_list_error_panel.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class MyRequestsListBody extends StatefulWidget {
  const MyRequestsListBody({
    super.key,
    required this.searchCtrl,
    required this.fieldDeco,
    required this.onOpenDetails,
    required this.onOpenEdit,
    required this.onConfirmDelete,
    this.category = HrRequestCategory.leave,
  });

  final TextEditingController searchCtrl;
  final InputDecoration Function(ColorScheme scheme, bool isDark) fieldDeco;
  final void Function(EmployeeRequest item) onOpenDetails;
  final void Function(EmployeeRequest item) onOpenEdit;
  final void Function(EmployeeRequest item) onConfirmDelete;
  final HrRequestCategory category;

  @override
  State<MyRequestsListBody> createState() => _MyRequestsListBodyState();
}

class _MyRequestsListBodyState extends State<MyRequestsListBody> {
  final ScrollController _scrollController = ScrollController();
  bool _loadMoreQueued = false;
  int _lastItemCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScrollOffset);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScrollOffset)
      ..dispose();
    super.dispose();
  }

  void _onScrollOffset() {
    if (!_scrollController.hasClients) return;
    _queueLoadMore(_scrollController.position);
  }

  void _scheduleNearEndCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _queueLoadMore(_scrollController.position);
    });
  }

  void _queueLoadMore(ScrollMetrics metrics) {
    if (_loadMoreQueued) return;
    if (!metrics.hasContentDimensions) return;
    final cubit = context.read<MyRequestsCubit>();
    final state = cubit.state;
    if (state.isLoading || state.loadingMore || !state.hasNextPage) return;

    final nearEnd = metrics.maxScrollExtent > 0 && metrics.extentAfter <= 280;
    final shortList = metrics.maxScrollExtent <= 0;
    if (!nearEnd && !shortList) return;

    _loadMoreQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMoreQueued = false;
      if (!mounted) return;
      context.read<MyRequestsCubit>().loadMore();
    });
  }

  bool _onScroll(ScrollNotification notification) {
    _queueLoadMore(notification.metrics);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<MyRequestsCubit, MyRequestsState>(
      listenWhen: (p, n) =>
          p.apiItems.length != n.apiItems.length ||
          p.loadingMore != n.loadingMore ||
          p.hasNextPage != n.hasNextPage,
      listener: (context, state) {
        if (state.loadingMore) return;
        if (state.apiItems.length == _lastItemCount && !state.hasNextPage) {
          return;
        }
        _lastItemCount = state.apiItems.length;
        _scheduleNearEndCheck();
      },
      builder: (context, state) {
        final cubit = context.read<MyRequestsCubit>();
        final leaveIds = leaveTypeIdsFrom(state.requestTypes);
        final visible = filterByCategory(
          items: state.visible,
          category: widget.category,
          leaveTypeIds: leaveIds,
        );

        if (state.isLoading && state.apiItems.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.hasError && state.apiItems.isEmpty) {
          return MyRequestsListErrorPanel(
            message: state.errorMessage ?? l10n.errorGeneric,
            onRetry: cubit.load,
          );
        }

        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: AppPullRefresh(
            onRefresh: cubit.load,
            refreshing: state.isLoading && state.apiItems.isEmpty,
            child: ListView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: [
                if (state.filtersOpen) ...[
                  MyRequestsFiltersCard(
                    state: state,
                    deco: widget.fieldDeco(scheme, isDark),
                    category: widget.category,
                  ),
                  const SizedBox(height: 12),
                ],

                if (visible.isEmpty)
                  MyRequestsListEmptyHint(message: l10n.noResults)
                else ...[
                  for (var i = 0; i < visible.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    MyRequestListCard(
                      request: visible[i],
                      onDetails: () => widget.onOpenDetails(visible[i]),
                      onEdit: visible[i].canEditOrCancel
                          ? () => widget.onOpenEdit(visible[i])
                          : null,
                      onDelete: visible[i].canEditOrCancel
                          ? () => widget.onConfirmDelete(visible[i])
                          : null,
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

class MyRequestsFab extends StatelessWidget {
  const MyRequestsFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: 16,
      child: FloatingActionButton(
        heroTag: null,
        onPressed: onPressed,
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        elevation: 8,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}
