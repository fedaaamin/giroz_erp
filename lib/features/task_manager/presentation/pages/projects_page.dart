import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/project.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubit/projects_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ProjectsCubit, ListViewState<Project>>(
      builder: (context, state) {
        final cubit = context.read<ProjectsCubit>();
        return EntityListScaffold<Project>(
          title: l10n.projects,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: ProjectsCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.name,
          subtitleBuilder: (item) =>
              '${item.owner} • ${(item.progress * 100).toStringAsFixed(0)}%',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Project(
                id: id,
                name: 'New Project',
                owner: 'Unassigned',
                status: 'Open',
                progress: 0,
                startDate: DateTime.now(),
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
