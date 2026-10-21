import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/customer_country.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';

class CustomerCreateState extends Equatable {
  const CustomerCreateState({
    this.loadingLookups = false,
    this.paymentTerms = const [],
    this.paymentTermsPage = 1,
    this.paymentTermsHasNext = false,
    this.paymentMethods = const [],
    this.countries = const [],
    this.countriesPage = 1,
    this.countriesHasNext = false,
  });

  final bool loadingLookups;
  final List<QuotationLookupOption> paymentTerms;
  final int paymentTermsPage;
  final bool paymentTermsHasNext;
  final List<QuotationLookupOption> paymentMethods;
  final List<CustomerCountry> countries;
  final int countriesPage;
  final bool countriesHasNext;

  CustomerCreateState copyWith({
    bool? loadingLookups,
    List<QuotationLookupOption>? paymentTerms,
    int? paymentTermsPage,
    bool? paymentTermsHasNext,
    List<QuotationLookupOption>? paymentMethods,
    List<CustomerCountry>? countries,
    int? countriesPage,
    bool? countriesHasNext,
  }) {
    return CustomerCreateState(
      loadingLookups: loadingLookups ?? this.loadingLookups,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      paymentTermsPage: paymentTermsPage ?? this.paymentTermsPage,
      paymentTermsHasNext: paymentTermsHasNext ?? this.paymentTermsHasNext,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      countries: countries ?? this.countries,
      countriesPage: countriesPage ?? this.countriesPage,
      countriesHasNext: countriesHasNext ?? this.countriesHasNext,
    );
  }

  @override
  List<Object?> get props => [
    loadingLookups,
    paymentTerms,
    paymentTermsPage,
    paymentTermsHasNext,
    paymentMethods,
    countries,
    countriesPage,
    countriesHasNext,
  ];
}
