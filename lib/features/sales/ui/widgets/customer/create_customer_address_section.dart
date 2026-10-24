import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/customer_country.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_lookup_menu.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_text_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_section_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CreateCustomerAddressSection extends StatelessWidget {
  const CreateCustomerAddressSection({
    super.key,
    required this.addressCtrl,
    required this.countries,
    required this.countriesPage,
    required this.countriesHasNext,
    required this.loadCountriesPage,
    required this.countryId,
    required this.governmentId,
    required this.onCountry,
    required this.onGovernment,
  });

  final TextEditingController addressCtrl;
  final List<CustomerCountry> countries;
  final int countriesPage;
  final bool countriesHasNext;
  final QuotationLookupPageLoader loadCountriesPage;
  final String? countryId;
  final String? governmentId;
  final ValueChanged<String?> onCountry;
  final ValueChanged<String?> onGovernment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return CreateCustomerSectionCard(
      title: l10n.customerAddress,
      child: Column(
        children: [
          CreateCustomerTextField(
            label: l10n.customerAddress,
            hint: l10n.customerAddress,
            controller: addressCtrl,
          ),
          const SizedBox(height: 12),
          CreateCustomerLookupMenu(
            label: l10n.country,
            hint: l10n.pleaseChooseCountry,
            options: [for (final country in countries) country.toOption()],
            pageNumber: countriesPage,
            hasNextPage: countriesHasNext,
            loadPage: loadCountriesPage,
            selectedId: countryId,
            searchable: true,
            onSelected: onCountry,
          ),
          const SizedBox(height: 12),
          CreateCustomerLookupMenu(
            label: l10n.government,
            hint: l10n.pleaseChooseGovernment,
            options: _statesFor(countries, countryId),
            pageNumber: 1,
            hasNextPage: false,
            loadPage: emptyLookupPage,
            selectedId: governmentId,
            onSelected: onGovernment,
          ),
        ],
      ),
    );
  }
}

List<QuotationLookupOption> _statesFor(
  List<CustomerCountry> countries,
  String? countryId,
) {
  final current = countryId?.trim() ?? '';
  if (current.isEmpty) return const [];
  for (final country in countries) {
    if (country.id == current) return country.states;
  }
  return const [];
}
