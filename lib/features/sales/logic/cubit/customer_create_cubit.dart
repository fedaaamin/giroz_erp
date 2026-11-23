import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/create_customer_draft.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/created_customer.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/customer_country.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer/customer_country_page.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customer_create_state.dart';

class CustomerCreateCubit extends Cubit<CustomerCreateState> {
  CustomerCreateCubit({required SalesRepository repository})
    : _repository = repository,
      super(const CustomerCreateState());

  final SalesRepository _repository;

  Future<void> loadLookups() async {
    emit(state.copyWith(loadingLookups: true));
    await Future.wait([loadPaymentTermsPage(1), loadCountriesPage(1)]);
    if (isClosed) return;
    emit(state.copyWith(loadingLookups: false));
  }

  Future<QuotationLookupPage> loadPaymentTermsPage(int pageNumber) async {
    try {
      final page = await _repository.getPaymentTerms(pageNumber: pageNumber);
      _keepPaymentTerms(page);
      return page;
    } catch (_) {
      return _failedPage(pageNumber, clearPaymentTerms: true);
    }
  }

  Future<QuotationLookupPage> loadCountriesPage(int pageNumber) async {
    try {
      final page = await _repository.getCountries(pageNumber: pageNumber);
      _keepCountries(page);
      return _countryOptions(page);
    } catch (_) {
      return _failedPage(pageNumber, clearCountries: true);
    }
  }

  Future<CreatedCustomer> create(CreateCustomerDraft draft) {
    return _repository.createCustomer(draft);
  }

  void _keepPaymentTerms(QuotationLookupPage page) {
    if (isClosed) return;
    emit(
      state.copyWith(
        paymentTerms: _mergeOptions(state.paymentTerms, page.items),
        paymentTermsPage: page.pageNumber,
        paymentTermsHasNext: page.hasNextPage,
      ),
    );
  }

  void _keepCountries(CustomerCountryPage page) {
    if (isClosed) return;
    emit(
      state.copyWith(
        countries: _mergeCountries(state.countries, page.items),
        countriesPage: page.pageNumber,
        countriesHasNext: page.hasNextPage,
      ),
    );
  }

  QuotationLookupPage _failedPage(
    int pageNumber, {
    bool clearPaymentTerms = false,
    bool clearCountries = false,
  }) {
    if (pageNumber == 1 && !isClosed) {
      emit(
        state.copyWith(
          paymentTerms: clearPaymentTerms
              ? const <QuotationLookupOption>[]
              : null,
          paymentTermsHasNext: clearPaymentTerms ? false : null,
          countries: clearCountries ? const <CustomerCountry>[] : null,
          countriesHasNext: clearCountries ? false : null,
        ),
      );
    }
    if (pageNumber > 1) throw StateError('lookup page failed');
    return QuotationLookupPage.fromFlatList(const [], pageNumber: pageNumber);
  }
}

List<QuotationLookupOption> _mergeOptions(
  List<QuotationLookupOption> current,
  List<QuotationLookupOption> incoming,
) {
  final ids = {for (final item in current) item.id};
  return [
    ...current,
    for (final item in incoming)
      if (item.id.trim().isNotEmpty && ids.add(item.id)) item,
  ];
}

List<CustomerCountry> _mergeCountries(
  List<CustomerCountry> current,
  List<CustomerCountry> incoming,
) {
  final ids = {for (final country in current) country.id};
  return [
    ...current,
    for (final country in incoming)
      if (country.id.trim().isNotEmpty && ids.add(country.id)) country,
  ];
}

QuotationLookupPage _countryOptions(CustomerCountryPage page) {
  return QuotationLookupPage(
    items: [for (final country in page.items) country.toOption()],
    pageNumber: page.pageNumber,
    pageSize: page.pageSize,
    totalCount: page.items.length,
    totalPages: page.totalPages,
    hasPreviousPage: page.pageNumber > 1,
    hasNextPage: page.hasNextPage,
  );
}
