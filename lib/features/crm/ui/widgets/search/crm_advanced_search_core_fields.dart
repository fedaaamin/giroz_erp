import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_field_deco.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAdvancedSearchCoreFields extends StatelessWidget {
  const CrmAdvancedSearchCoreFields({
    super.key,
    required this.searchCtrl,
    required this.salesPerson,
    required this.customer,
    required this.source,
    required this.salesPersons,
    required this.customers,
    required this.onSalesPersonChanged,
    required this.onCustomerChanged,
    required this.onSourceChanged,
  });

  final TextEditingController searchCtrl;
  final String? salesPerson;
  final String? customer;
  final LeadSourceFilter? source;
  final List<CrmNamedOption> salesPersons;
  final List<CrmNamedOption> customers;
  final ValueChanged<String?> onSalesPersonChanged;
  final ValueChanged<String?> onCustomerChanged;
  final ValueChanged<LeadSourceFilter?> onSourceChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    InputDecoration fieldDeco(String hint) =>
        crmAdvancedSearchFieldDeco(hint: hint, scheme: scheme, isDark: isDark);

    String sourceLabel(LeadSourceFilter filter) => switch (filter) {
          LeadSourceFilter.campaign => l10n.crmSourceCampaign,
          LeadSourceFilter.outside => l10n.crmSourceOutside,
          LeadSourceFilter.other => l10n.crmSourceOther,
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CrmAdvancedSearchFieldLabel(l10n.crmSearchLabel),
        TextField(
          controller: searchCtrl,
          textInputAction: TextInputAction.next,
          decoration: fieldDeco(l10n.crmSearchHint).copyWith(
            suffixIcon: const Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        CrmAdvancedSearchFieldLabel(l10n.crmSalesPersons),
        DropdownButtonFormField<String?>(
          initialValue: salesPerson,
          isExpanded: true,
          decoration: fieldDeco(l10n.crmSelectSalesPerson),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                l10n.crmSelectSalesPerson,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...salesPersons.map(
              (person) => DropdownMenuItem(
                value: person.id,
                child: Text(
                  person.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onSalesPersonChanged,
        ),
        const SizedBox(height: 12),
        CrmAdvancedSearchFieldLabel(l10n.crmCustomer),
        DropdownButtonFormField<String?>(
          initialValue: customer,
          isExpanded: true,
          decoration: fieldDeco(l10n.crmSelectCustomer),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                l10n.crmSelectCustomer,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...customers.map(
              (c) => DropdownMenuItem(
                value: c.id,
                child: Text(
                  c.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onCustomerChanged,
        ),
        const SizedBox(height: 12),
        CrmAdvancedSearchFieldLabel(l10n.crmSource),
        CrmAdvancedSearchSourceDropdown<LeadSourceFilter?>(
          value: source,
          scheme: scheme,
          isDark: isDark,
          decoration: fieldDeco(l10n.crmSelectSource),
          hint: l10n.crmSelectSource,
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                l10n.crmSelectSource,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...LeadSourceFilter.values.map(
              (filter) => DropdownMenuItem(
                value: filter,
                child: Text(
                  sourceLabel(filter),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onSourceChanged,
        ),
      ],
    );
  }
}
