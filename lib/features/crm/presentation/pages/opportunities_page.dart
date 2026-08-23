import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/crm/domain/entities/opportunity.dart';
import 'package:giroz_erp/features/crm/presentation/cubit/opportunities_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OpportunitiesPage extends StatelessWidget {
  const OpportunitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<OpportunitiesCubit, ListViewState<Opportunity>>(
      builder: (context, state) {
        final cubit = context.read<OpportunitiesCubit>();
        return EntityListScaffold<Opportunity>(
          title: l10n.opportunities,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: OpportunitiesCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.title,
          subtitleBuilder: (item) =>
              '${item.customerName} • ${item.amount.toStringAsFixed(0)} • ${item.stage} • ${AppDateFormatter.short(item.closeDate, locale: locale)}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Opportunity(
                id: id,
                title: l10n.newOpportunity,
                customerName: 'New Customer',
                amount: 10000,
                stage: 'Qualification',
                status: 'Open',
                closeDate: DateTime.now().add(const Duration(days: 30)),
              ),
            );
          },
          onItemTap: (item) {
            if (item.status == 'Open') {
              cubit.update(item.copyWith(status: 'Won', stage: 'Closed'));
            }
          },
        );
      },
    );
  }
}
