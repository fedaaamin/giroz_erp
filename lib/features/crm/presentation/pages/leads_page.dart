import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/cubit/leads_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadsPage extends StatelessWidget {
  const LeadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<LeadsCubit, ListViewState<Lead>>(
      builder: (context, state) {
        final cubit = context.read<LeadsCubit>();
        return EntityListScaffold<Lead>(
          title: l10n.leads,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: LeadsCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.company,
          subtitleBuilder: (item) =>
              '${item.name} • ${item.source} • ${item.owner}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Lead(
                id: id,
                name: 'New Lead',
                company: 'Unknown Co',
                source: 'Manual',
                stage: LeadStage.lead,
                email: 'lead_$id@example.com',
                createdAt: DateTime.now(),
              ),
            );
          },
          onItemTap: (item) {
            if (item.stage.isTerminal) return;
            final nextIndex = item.stage.index + 1;
            if (nextIndex >= LeadStage.values.length) return;
            cubit.update(item.copyWith(stage: LeadStage.values[nextIndex]));
          },
        );
      },
    );
  }
}
