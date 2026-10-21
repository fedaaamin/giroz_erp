import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/sales/data/models/eligible_delivery.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/models/return_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/sales_paged_list.dart';
import 'package:giroz_erp/features/sales/data/models/sales_return.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';

class ReturnsCubit extends Cubit<ListViewState<SalesReturn>> {
  ReturnsCubit({required SalesRepository repository})
      : _repository = repository,
        super(const ListViewState<SalesReturn>());

  final SalesRepository _repository;

  String? customerFilter;

  bool get filtersActive =>
      state.query.trim().isNotEmpty ||
      state.statusFilter != null ||
      customerFilter != null;

  List<String> get customerOptions =>
      _names(state.items.map((item) => item.customerName));

  List<String> get statusOptions =>
      _names(state.items.map((item) => item.status));

  List<String> _names(Iterable<String> values) {
    return {
      for (final value in values)
        if (value.trim().isNotEmpty) value,
    }.toList()..sort();
  }

  Future<SalesReturn> getReturn(String id) {
    return _repository.getReturnById(id);
  }

  Future<QuotationLookupPage> loadReturnCustomers({
    int pageNumber = 1,
    int pageSize = 20,
  }) {
    return _repository.getReturnCustomers(
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  Future<EligibleDeliveryPage> loadEligibleDeliveries({
    String? customer,
    int pageNumber = 1,
    int pageSize = 20,
  }) {
    return _repository.getEligibleDeliveries(
      customer: customer,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  Future<List<ReturnableDeliveryItem>> loadReturnableItems(
    String deliveryId,
  ) {
    return _repository.getReturnableItems(deliveryId);
  }

  Future<SalesReturn> receive(String id) async {
    final updated = await _repository.receiveReturn(id);
    _replace(updated);
    return updated;
  }

  Future<SalesReturn> updateItem({
    required String returnId,
    required String itemId,
    required double quantity,
    String? issueNote,
  }) async {
    final updated = await _repository.updateReturnItem(
      returnId: returnId,
      itemId: itemId,
      quantity: quantity,
      issueNote: issueNote,
    );
    _replace(updated);
    return updated;
  }

  Future<SalesReturn> deleteItem({
    required String returnId,
    required String itemId,
  }) async {
    final updated = await _repository.deleteReturnItem(
      returnId: returnId,
      itemId: itemId,
    );
    _replace(updated);
    return updated;
  }

  Future<SalesReturn> confirm(String id) async {
    final updated = await _repository.confirmReturn(id);
    _replace(updated);
    return updated;
  }

  Future<SalesReturn> cancel(String id) async {
    final updated = await _repository.cancelReturn(id);
    _replace(updated);
    return updated;
  }

  Future<void> delete(String id) async {
    await _repository.deleteReturn(id);
    final items = state.items.where((item) => item.id != id).toList(
      growable: false,
    );
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          customerFilter,
        ),
      ),
    );
  }

  Future<String> downloadPdf(SalesReturn salesReturn) {
    return _repository.downloadReturnPdf(
      id: salesReturn.id,
      fileName: salesReturn.number,
    );
  }

  void _replace(SalesReturn updated) {
    final items = state.items
        .map((item) => item.id == updated.id ? updated : item)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          customerFilter,
        ),
      ),
    );
  }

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
      final page = await _repository.getReturns(pageNumber: 1);
      _emitPage(page, replace: true);
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load returns',
          loadingMore: false,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;
    final nextPage = state.pageNumber + 1;
    emit(state.copyWith(loadingMore: true));
    try {
      final page = await _repository.getReturns(pageNumber: nextPage);
      _emitPage(page, replace: false);
    } catch (_) {
      emit(state.copyWith(loadingMore: false));
    }
  }

  void _emitPage(SalesPagedList<SalesReturn> page, {required bool replace}) {
    final items = replace ? page.items : _appendReturns(page.items);
    final added = items.length - state.items.length;
    emit(
      state.copyWith(
        status: ListStatus.success,
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          customerFilter,
        ),
        pageNumber: page.pageNumber,
        hasNextPage: replace ? page.hasNextPage : added > 0 && page.hasNextPage,
        loadingMore: false,
        clearError: true,
      ),
    );
  }

  List<SalesReturn> _appendReturns(List<SalesReturn> incoming) {
    final ids = {for (final item in state.items) item.id};
    final next = List<SalesReturn>.of(state.items);
    for (final item in incoming) {
      if (item.id.isNotEmpty && !ids.add(item.id)) continue;
      next.add(item);
    }
    return next;
  }

  void search(String query) {
    emit(
      state.copyWith(
        query: query,
        visibleItems: _applyFilters(
          state.items,
          query,
          state.statusFilter,
          customerFilter,
        ),
      ),
    );
  }

  void filterByStatus(String? status) {
    emit(
      state.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
        visibleItems: _applyFilters(
          state.items,
          state.query,
          status,
          customerFilter,
        ),
      ),
    );
  }

  void applyFilters({
    required String query,
    String? status,
    String? customer,
  }) {
    customerFilter = customer;
    emit(
      state.copyWith(
        query: query,
        statusFilter: status,
        clearStatusFilter: status == null,
        visibleItems: _applyFilters(state.items, query, status, customer),
      ),
    );
  }

  void resetFilters() {
    customerFilter = null;
    emit(
      state.copyWith(
        query: '',
        clearStatusFilter: true,
        visibleItems: _applyFilters(state.items, '', null, null),
      ),
    );
  }

  Future<void> add(CreateSalesReturnRequest request) async {
    final created = await _repository.createReturn(request);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          customerFilter,
        ),
      ),
    );
  }

  Future<void> update(SalesReturn salesReturn) async {
    final updated = await _repository.updateReturn(salesReturn);
    final items = state.items
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          customerFilter,
        ),
      ),
    );
  }

  List<SalesReturn> _applyFilters(
    List<SalesReturn> source,
    String query,
    String? status,
    String? customer,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesCustomer =
          customer == null || item.customerName == customer;
      final matchesQuery = q.isEmpty ||
          item.number.toLowerCase().contains(q) ||
          item.orderNumber.toLowerCase().contains(q) ||
          item.customerName.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
      return matchesStatus && matchesCustomer && matchesQuery;
    }).toList(growable: false);
  }
}
