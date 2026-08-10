import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/assignment.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubit/assignments_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AssignmentsPage extends StatelessWidget {
  const AssignmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<AssignmentsCubit, ListViewState<Assignment>>(
      builder: (context, state) {
        final cubit = context.read<AssignmentsCubit>();
        return EntityListScaffold<Assignment>(
          title: l10n.assignments,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: AssignmentsCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.taskTitle,
          subtitleBuilder: (item) =>
              '${item.assignee} • ${item.role} • ${AppDateFormatter.short(item.assignedAt, locale: locale)}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Assignment(
                id: id,
                taskTitle: 'New Task',
                assignee: 'Unassigned',
                role: 'Contributor',
                status: 'Active',
                assignedAt: DateTime.now(),
              ),
            );
          },
          onItemTap: (item) {
            if (item.status == 'Active') {
              cubit.update(item.copyWith(status: 'Closed'));
            }
          },
        );
      },
    );
  }
}
