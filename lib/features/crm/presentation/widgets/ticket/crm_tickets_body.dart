import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_catalog_search_field.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_catalog_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_models.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmTicketsBody extends StatelessWidget {
  const CrmTicketsBody({
    super.key,
    required this.searchController,
    required this.searchFocus,
    required this.query,
    required this.items,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onAdd,
    required this.onOpenTicket,
    required this.onMore,
  });

  final TextEditingController searchController;
  final FocusNode searchFocus;
  final String query;
  final List<CrmTicket> items;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final VoidCallback onAdd;
  final ValueChanged<CrmTicket> onOpenTicket;
  final ValueChanged<CrmTicket> onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              CrmCatalogSearchField(
                controller: searchController,
                focusNode: searchFocus,
                query: query,
                hintText: l10n.crmSearchTicketsHint,
                onChanged: onQueryChanged,
                onClear: onClearQuery,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: onAdd,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    l10n.crmAddTicket,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    l10n.crmNoTicketsFound,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final ticket = items[index];
                    return CrmCatalogCard(
                      title: ticket.title.mock(context),
                      description:
                          '${ticket.customer.mock(context)} • ${ticket.status.mock(context)}\n${ticket.description.mock(context)}',
                      icon: ticket.icon,
                      isErrorAccent: ticket.isErrorAccent,
                      onMore: () => onMore(ticket),
                      onTap: () => onOpenTicket(ticket),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
