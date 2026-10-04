import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';

class QuotationFormLookups extends Equatable {
  const QuotationFormLookups({
    required this.customers,
    required this.items,
    required this.unitMeasures,
    required this.paymentTerms,
    required this.paymentMethods,
    required this.currencies,
    required this.statuses,
    required this.leads,
    required this.salesUsers,
    required this.baseCurrencyId,
  });

  final List<QuotationLookupOption> customers;
  final List<QuotationLookupOption> items;
  final List<QuotationLookupOption> unitMeasures;
  final List<QuotationLookupOption> paymentTerms;
  final List<QuotationLookupOption> paymentMethods;
  final List<QuotationLookupOption> currencies;
  final List<QuotationLookupOption> statuses;
  final List<QuotationLookupOption> leads;
  final List<QuotationLookupOption> salesUsers;
  final String baseCurrencyId;

  factory QuotationFormLookups.fromJson(Map<String, dynamic> json) {
    return QuotationFormLookups(
      customers: _optionsAt(json, 'customers'),
      items: _optionsAt(json, 'items'),
      unitMeasures: _optionsAt(json, 'unitMeasures'),
      paymentTerms: _optionsAt(json, 'paymentTerms'),
      paymentMethods: _optionsAt(json, 'paymentMethods'),
      currencies: _optionsAt(json, 'currencies'),
      statuses: _optionsAt(json, 'statuses'),
      leads: _optionsAt(json, 'leads'),
      salesUsers: _optionsAt(json, 'salesUsers'),
      baseCurrencyId: jsonText(jsonAt(json, 'baseCurrencyId')),
    );
  }

  /// Draft status id from lookups (`Text` = Draft). Fallback `"1"`.
  String get draftStatusId {
    for (final status in statuses) {
      if (status.name.trim().toLowerCase() == 'draft') return status.id;
    }
    return '1';
  }

  QuotationLookupOption? optionById(
    List<QuotationLookupOption> options,
    String id,
  ) {
    if (id.trim().isEmpty) return null;
    for (final option in options) {
      if (option.id == id) return option;
    }
    return null;
  }

  @override
  List<Object?> get props => [
        customers,
        items,
        unitMeasures,
        paymentTerms,
        paymentMethods,
        currencies,
        statuses,
        leads,
        salesUsers,
        baseCurrencyId,
      ];
}

List<QuotationLookupOption> _optionsAt(Map<String, dynamic> json, String key) {
  return [
    for (final item in jsonMaps(jsonAt(json, key)))
      QuotationLookupOption.fromJson(item),
  ];
}
