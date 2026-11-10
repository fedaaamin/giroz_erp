import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';

class CustomersCubit extends Cubit<ListViewState<QuotationLookupOption>> {
  CustomersCubit({required SalesRepository repository})
      : _repository = repository,
        super(const ListViewState<QuotationLookupOption>());

  final SalesRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ListStatus.loading,
        clearError: true,
        pageNumber: 1,
        hasNextPage: false,
        loadingMore: false,
      ),
    );
    try {
      final page = await _repository.getCustomers(pageNumber: 1);
      _emitPage(page, replace: true);
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: error.message,
          loadingMore: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load customers',
          loadingMore: false,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;
    emit(state.copyWith(loadingMore: true));
    try {
      final page = await _repository.getCustomers(
        pageNumber: state.pageNumber + 1,
      );
      _emitPage(page, replace: false);
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: 'Failed to load customers',
        ),
      );
    }
  }

  void prepend(QuotationLookupOption customer) {
    if (customer.id.isEmpty) return;
    final items = [
      customer,
      for (final item in state.items)
        if (item.id != customer.id) item,
    ];
    emit(
      state.copyWith(
        status: ListStatus.success,
        items: items,
        visibleItems: items,
        clearError: true,
      ),
    );
  }

  void _emitPage(QuotationLookupPage page, {required bool replace}) {
    final items = replace
        ? page.items
        : _appendCustomers(page.items);
    emit(
      state.copyWith(
        status: ListStatus.success,
        items: items,
        visibleItems: items,
        pageNumber: page.pageNumber,
        hasNextPage: page.hasNextPage,
        loadingMore: false,
        clearError: true,
      ),
    );
  }

  List<QuotationLookupOption> _appendCustomers(
    List<QuotationLookupOption> incoming,
  ) {
    final ids = {for (final item in state.items) item.id};
    final next = List<QuotationLookupOption>.of(state.items);
    for (final item in incoming) {
      if (item.id.isEmpty || !ids.add(item.id)) continue;
      next.add(item);
    }
    return next;
  }
}
