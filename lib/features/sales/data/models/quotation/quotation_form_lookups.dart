import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_price_permissions.dart';

/// Payload from `GET /api/sales/quotations/form-data`.
class QuotationFormLookups extends Equatable {
  const QuotationFormLookups({
    required this.customers,
    required this.paymentTerms,
    required this.salesPersons,
    required this.currencies,
    required this.taxes,
    required this.leads,
    required this.isLeadRequired,
    required this.baseCurrencyId,
    required this.permissions,
    this.defaultTaxId = '',
    this.isTaxLocked = false,
  });

  final List<QuotationLookupOption> customers;
  final List<QuotationLookupOption> paymentTerms;
  final List<QuotationLookupOption> salesPersons;
  final List<QuotationLookupOption> currencies;
  final List<QuotationLookupOption> taxes;
  final List<QuotationLookupOption> leads;
  final bool isLeadRequired;
  final String baseCurrencyId;
  final QuotationPricePermissions permissions;
  final String defaultTaxId;
  final bool isTaxLocked;

  factory QuotationFormLookups.fromJson(Map<String, dynamic> json) {
    return QuotationFormLookups(
      customers: _optionsAt(json, 'Customers'),
      paymentTerms: _optionsAt(json, 'PaymentTerms'),
      salesPersons: _optionsAt(json, 'SalesPersons'),
      currencies: _optionsAt(json, 'Currencies'),
      taxes: _taxOptionsAt(json, 'Taxes'),
      leads: _optionsAt(json, 'Leads'),
      isLeadRequired: jsonFlag(jsonAt(json, 'IsLeadRequired')),
      baseCurrencyId: jsonText(jsonAt(json, 'BaseCurrencyId')),
      permissions: QuotationPricePermissions.fromJson(
        jsonMap(jsonAt(json, 'Permissions')) ?? const {},
      ),
      defaultTaxId: jsonText(jsonAt(json, 'DefaultTaxId')),
      isTaxLocked: jsonFlag(jsonAt(json, 'IsTaxLocked')),
    );
  }

  QuotationFormLookups includingPaymentTerm(QuotationLookupOption term) {
    final id = term.id.trim();
    if (id.isEmpty) return this;
    for (final item in paymentTerms) {
      if (item.id == id) return this;
    }
    return QuotationFormLookups(
      customers: customers,
      paymentTerms: [term, ...paymentTerms],
      salesPersons: salesPersons,
      currencies: currencies,
      taxes: taxes,
      leads: leads,
      isLeadRequired: isLeadRequired,
      baseCurrencyId: baseCurrencyId,
      permissions: permissions,
      defaultTaxId: defaultTaxId,
      isTaxLocked: isTaxLocked,
    );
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
        paymentTerms,
        salesPersons,
        currencies,
        taxes,
        leads,
        isLeadRequired,
        baseCurrencyId,
        permissions,
        defaultTaxId,
        isTaxLocked,
      ];
}

List<QuotationLookupOption> _optionsAt(Map<String, dynamic> json, String key) {
  return [
    for (final item in jsonMaps(jsonAt(json, key)))
      QuotationLookupOption.fromJson(item),
  ];
}

List<QuotationLookupOption> _taxOptionsAt(Map<String, dynamic> json, String key) {
  return [
    for (final item in jsonMaps(jsonAt(json, key)))
      QuotationLookupOption.fromTaxJson(item),
  ];
}
