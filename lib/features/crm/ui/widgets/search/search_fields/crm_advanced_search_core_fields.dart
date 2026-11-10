import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filter/lead_source_lookup.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/crm_search_field_style.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/crm_dropDown_field.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/label_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAdvancedSearchCoreFields extends StatelessWidget {
  const CrmAdvancedSearchCoreFields({
    super.key,
    required this.searchCtrl,
    required this.salesPerson,
    required this.customer,
    required this.sourceId,
    required this.leadSources,
    required this.salesPersons,
    required this.customers,
    required this.onSalesPersonChanged,
    required this.onCustomerChanged,
    required this.onSourceChanged,
  });

  final TextEditingController searchCtrl;
  final String? salesPerson;
  final String? customer;
  final String? sourceId;
  final List<CrmLookupModel> leadSources;
  final List<CrmLookupModel> salesPersons;
  final List<CrmLookupModel> customers;
  final ValueChanged<String?> onSalesPersonChanged;
  final ValueChanged<String?> onCustomerChanged;
  final ValueChanged<String?> onSourceChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canListCustomers = SalesClaimAccess.canListCustomers(
      context.watch<ClaimsCubit>().state,
    );
    InputDecoration fieldDeco(String hint) =>
        crmSearchFieldStyle(hint: hint, scheme: scheme, isDark: isDark);
    final sources = LeadSourceLookup.options(leadSources);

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
            if (canListCustomers)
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
          onChanged: canListCustomers ? onCustomerChanged : null,
        ),
        const SizedBox(height: 12),
        CrmAdvancedSearchFieldLabel(l10n.crmSource),
        CrmSearchSourceDropdown<String?>(
          value: sourceId,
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
            ...sources.map(
              (item) => DropdownMenuItem(
                value: item.id,
                child: Text(
                  item.name,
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
