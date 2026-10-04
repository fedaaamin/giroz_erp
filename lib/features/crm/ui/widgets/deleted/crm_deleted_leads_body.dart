import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/crm/data/models/deleted_lead.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/features/crm/ui/widgets/deleted/crm_deleted_leads_list.dart';
import 'package:giroz_erp/features/crm/ui/widgets/desgin/crm_catalog_search_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmDeletedLeadsBody extends StatelessWidget {
  const CrmDeletedLeadsBody({
    super.key,
    required this.searchController,
    required this.searchFocus,
    required this.query,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.filter,
  });

  final TextEditingController searchController;
  final FocusNode searchFocus;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final List<DeletedLead> Function(List<DeletedLead> source) filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<CrmCubit, CrmState>(
      buildWhen: (p, c) =>
          p.deletedLeads != c.deletedLeads ||
          p.deletedLeadsLoading != c.deletedLeadsLoading,
      builder: (context, state) {
        final items = filter(state.deletedLeads);
        return AppPullRefresh(
          onRefresh: () => context.read<CrmCubit>().loadDeletedLeads(),
          refreshing: state.deletedLeadsLoading,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: CrmCatalogSearchField(
                  controller: searchController,
                  focusNode: searchFocus,
                  query: query,
                  hintText: l10n.crmSearchDeletedLeadsHint,
                  onChanged: onQueryChanged,
                  onClear: onClearQuery,
                ),
              ),
              Expanded(
                child: CrmDeletedLeadsList(
                  items: items,
                  scheme: scheme,
                  loading: state.deletedLeadsLoading,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
