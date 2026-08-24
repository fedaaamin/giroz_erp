import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/hr/domain/entities/leave_request.dart';
import 'package:giroz_erp/features/hr/presentation/cubit/leave_requests_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeaveRequestsPage extends StatelessWidget {
  const LeaveRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<LeaveRequestsCubit, ListViewState<LeaveRequest>>(
      builder: (context, state) {
        final cubit = context.read<LeaveRequestsCubit>();
        return EntityListScaffold<LeaveRequest>(
          title: l10n.leaveRequests,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: LeaveRequestsCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) {
            final l = item.localized(context);
            return '${l.employeeName} • ${l.type}';
          },
          subtitleBuilder: (item) =>
              '${AppDateFormatter.short(item.fromDate, locale: locale)} → ${AppDateFormatter.short(item.toDate, locale: locale)}',
          statusBuilder: (item) => item.localized(context).status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            final now = DateTime.now();
            cubit.add(
              LeaveRequest(
                id: id,
                employeeName: 'New Employee',
                type: 'Annual',
                fromDate: now,
                toDate: now.add(const Duration(days: 2)),
                status: 'Pending',
                reason: 'Personal',
              ),
            );
          },
          onItemTap: (item) {
            if (item.status == 'Pending') {
              cubit.update(item.copyWith(status: 'Approved'));
            }
          },
        );
      },
    );
  }
}
