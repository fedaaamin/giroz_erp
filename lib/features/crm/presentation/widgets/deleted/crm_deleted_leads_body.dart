import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/domain/entities/deleted_lead.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/deleted/deleted_lead_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_catalog_search_field.dart';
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

    return Column(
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
          child: BlocBuilder<CrmCubit, CrmState>(
            buildWhen: (p, c) => p.deletedLeads != c.deletedLeads,
            builder: (context, state) {
              final items = filter(state.deletedLeads);
              if (items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_off_outlined,
                          size: 48,
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.crmNoDeletedLeadsFound,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return DeletedLeadCard(lead: items[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
