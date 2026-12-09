import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/claims/sales_list_scope.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/models/return/return_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_paged_list.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/data/models/return/returnable_delivery_item.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/eligible_delivery_page.dart';

class ReturnsCubit extends Cubit<ListViewState<SalesReturn>> {
  ReturnsCubit({
    required SalesRepository repository,
    required ClaimsCubit claims,
    required AuthCubit auth,
  }) : _repository = repository,
       _claims = claims,
       _auth = auth,
       super(const ListViewState<SalesReturn>());

  final SalesRepository _repository;
  final ClaimsCubit _claims;
  final AuthCubit _auth;

  String? get _scopedSalesPersonId => SalesListScope.salesPersonId(
    claims: _claims,
    auth: _auth,
    canViewAll: SalesClaimAccess.canViewAllReturns,
  );

  bool get filtersActive =>
      state.query.trim().isNotEmpty || state.statusFilter != null;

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

  Future<List<ReturnableDeliveryItem>> loadReturnableItems(String deliveryId) {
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
    final items = state.items
        .where((item) => item.id != id)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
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
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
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
      final page = await _repository.getReturns(
        pageNumber: 1,
        searchTerm: state.query,
        salesPersonId: _scopedSalesPersonId,
      );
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
      final page = await _repository.getReturns(
        pageNumber: nextPage,
        searchTerm: state.query,
        salesPersonId: _scopedSalesPersonId,
      );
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
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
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
        visibleItems: _applyFilters(state.items, query, state.statusFilter),
      ),
    );
  }

  void filterByStatus(String? status) {
    emit(
      state.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
        visibleItems: _applyFilters(state.items, state.query, status),
      ),
    );
  }

  void applyFilters({required String query, String? status}) {
    emit(
      state.copyWith(
        query: query,
        statusFilter: status,
        clearStatusFilter: status == null,
        visibleItems: _applyFilters(state.items, query, status),
      ),
    );
    load();
  }

  void resetFilters() {
    emit(
      state.copyWith(
        query: '',
        clearStatusFilter: true,
        visibleItems: _applyFilters(state.items, '', null),
      ),
    );
    load();
  }

  Future<void> add(CreateSalesReturnRequest request) async {
    final created = await _repository.createReturn(request);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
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
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  List<SalesReturn> _applyFilters(
    List<SalesReturn> source,
    String query,
    String? status,
  ) {
    final q = query.trim().toLowerCase();
    return source
        .where((item) {
          final matchesStatus =
              status == null ||
              item.status.toLowerCase() == status.toLowerCase();
          final matchesQuery =
              q.isEmpty ||
              item.number.toLowerCase().contains(q) ||
              item.orderNumber.toLowerCase().contains(q) ||
              item.customerName.toLowerCase().contains(q) ||
              item.status.toLowerCase().contains(q);
          return matchesStatus && matchesQuery;
        })
        .toList(growable: false);
  }
}
