import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/claims/sales_list_scope.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_paged_list.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery_create_result.dart';

class DeliveriesCubit extends Cubit<ListViewState<Delivery>> {
  DeliveriesCubit({
    required SalesRepository repository,
    required ClaimsCubit claims,
    required AuthCubit auth,
  }) : _repository = repository,
       _claims = claims,
       _auth = auth,
       super(const ListViewState<Delivery>());

  final SalesRepository _repository;
  final ClaimsCubit _claims;
  final AuthCubit _auth;

  String? get _scopedSalesPersonId => SalesListScope.salesPersonId(
    claims: _claims,
    auth: _auth,
    canViewAll: SalesClaimAccess.canViewAllDeliveries,
  );

  static const statuses = ['Pending', 'In Progress', 'Completed', 'Cancelled'];

  bool get filtersActive =>
      state.query.trim().isNotEmpty || state.statusFilter != null;

  Future<Delivery> fetchDetail(String id) {
    return _repository.getDeliveryById(id);
  }

  Future<String> downloadPdf(Delivery delivery) {
    return _repository.downloadDeliveryPdf(
      id: delivery.id,
      fileName: delivery.number,
    );
  }

  Future<Delivery> updateShipDate(String id, DateTime shipDate) async {
    final updated = await _repository.updateDeliveryShipDate(
      id: id,
      shipDate: shipDate,
    );
    _replaceDelivery(updated);
    return updated;
  }

  Future<DeliveryCreateResult> markDelivered(String id) async {
    final result = await _repository.markDeliveryDelivered(id);
    _replaceDelivery(result.delivery);
    return result;
  }

  Future<String> cancelDelivery(String id) async {
    final message = await _repository.cancelDelivery(id);
    await load();
    return message;
  }

  Future<String> deleteDelivery(String id) async {
    final message = await _repository.deleteDelivery(id);
    await load();
    return message;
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
      final page = await _repository.getDeliveries(
        pageNumber: 1,
        searchTerm: state.query,
        salesPersonId: _scopedSalesPersonId,
      );
      _emitPage(page, replace: true);
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load deliveries',
          loadingMore: false,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;
    emit(state.copyWith(loadingMore: true));
    try {
      final page = await _repository.getDeliveries(
        pageNumber: state.pageNumber + 1,
        searchTerm: state.query,
        salesPersonId: _scopedSalesPersonId,
      );
      _emitPage(page, replace: false);
    } catch (_) {
      emit(state.copyWith(loadingMore: false));
    }
  }

  void _emitPage(SalesPagedList<Delivery> page, {required bool replace}) {
    final items = replace ? page.items : _appendDeliveries(page.items);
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

  List<Delivery> _appendDeliveries(List<Delivery> incoming) {
    final ids = {for (final item in state.items) item.id};
    final next = List<Delivery>.of(state.items);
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

  Future<void> add(Delivery delivery) async {
    final created = await _repository.addDelivery(delivery);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  void _replaceDelivery(Delivery updated) {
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

  Future<void> update(Delivery delivery) async {
    final updated = await _repository.updateDelivery(delivery);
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

  List<Delivery> _applyFilters(
    List<Delivery> source,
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
