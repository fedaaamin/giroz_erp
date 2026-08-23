import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/task_item.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubit/tasks_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<TasksCubit, ListViewState<TaskItem>>(
      builder: (context, state) {
        final cubit = context.read<TasksCubit>();
        return EntityListScaffold<TaskItem>(
          title: l10n.tasks,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: TasksCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.title,
          subtitleBuilder: (item) =>
              '${item.projectName} • ${item.assignee} • Due ${AppDateFormatter.short(item.dueDate, locale: locale)}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              TaskItem(
                id: id,
                title: l10n.newTask,
                projectName: 'ERP Mobile Rollout',
                assignee: 'Unassigned',
                priority: 'Medium',
                status: 'Open',
                dueDate: DateTime.now().add(const Duration(days: 5)),
              ),
            );
          },
          onItemTap: (item) {
            final next = item.status == 'Open' ? 'In Progress' : item.status;
            cubit.update(item.copyWith(status: next));
          },
        );
      },
    );
  }
}
