import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/claims/sales_list_scope.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_paged_list.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_state.dart';

class OrdersCubit extends Cubit<OrdersListState> {
  OrdersCubit({
    required SalesRepository repository,
    required ClaimsCubit claims,
    required AuthCubit auth,
  }) : _repository = repository,
       _claims = claims,
       _auth = auth,
       super(const OrdersListState());

  final SalesRepository _repository;
  final ClaimsCubit _claims;
  final AuthCubit _auth;

  String? get _scopedSalesPersonId => SalesListScope.salesPersonId(
    claims: _claims,
    auth: _auth,
    canViewAll: SalesClaimAccess.canViewAllOrders,
  );

  static const customers = [
    'Global Logistics Inc.',
    'Horizon Tech Solutions',
    'Apex Retail Ventures',
    'Blue Coast Marine',
    'Pinnacle Consulting',
  ];

  static const currencies = ['EGP', 'USD', 'EUR', 'GBP'];

  static const paymentTerms = [
    'Net 30',
    'Net 60',
    'COD (Cash on Delivery)',
    'Advance Payment',
  ];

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
      final page = await _repository.getOrders(
        pageNumber: 1,
        searchTerm: state.query,
        salesPersonId: _scopedSalesPersonId,
      );
      _emitPage(page, replace: true);
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load orders',
          loadingMore: false,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;
    emit(state.copyWith(loadingMore: true));
    try {
      final page = await _repository.getOrders(
        pageNumber: state.pageNumber + 1,
        searchTerm: state.query,
        salesPersonId: _scopedSalesPersonId,
      );
      _emitPage(page, replace: false);
    } catch (_) {
      emit(state.copyWith(loadingMore: false));
    }
  }

  void _emitPage(SalesPagedList<SalesOrder> page, {required bool replace}) {
    final items = replace ? page.items : _appendOrders(page.items);
    final added = items.length - state.items.length;
    emit(
      state.copyWith(
        status: ListStatus.success,
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          state.salesRepFilter,
        ),
        pageNumber: page.pageNumber,
        hasNextPage: replace ? page.hasNextPage : added > 0 && page.hasNextPage,
        loadingMore: false,
        clearError: true,
      ),
    );
  }

  List<SalesOrder> _appendOrders(List<SalesOrder> incoming) {
    final ids = {for (final item in state.items) item.id};
    final next = List<SalesOrder>.of(state.items);
    for (final item in incoming) {
      if (item.id.isNotEmpty && !ids.add(item.id)) continue;
      next.add(item);
    }
    return next;
  }

  void applyFilters({String? query, String? status, String? salesRep}) {
    final nextQuery = query ?? state.query;
    emit(
      state.copyWith(
        query: nextQuery,
        statusFilter: status,
        clearStatusFilter: status == null,
        salesRepFilter: salesRep,
        clearSalesRepFilter: salesRep == null,
        visibleItems: _applyFilters(state.items, nextQuery, status, salesRep),
      ),
    );
    load();
  }

  void resetFilters() {
    emit(
      state.copyWith(
        query: '',
        clearStatusFilter: true,
        clearSalesRepFilter: true,
        visibleItems: state.items,
      ),
    );
    load();
  }

  Future<void> add(SalesOrder order) async {
    final created = await _repository.addOrder(order);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          state.salesRepFilter,
        ),
      ),
    );
  }

  Future<void> update(SalesOrder order) async {
    final updated = await _repository.updateOrder(order);
    _replaceOrInsert(updated);
  }

  Future<void> delete(String id) async {
    await _repository.deleteOrder(id);
    final items = state.items
        .where((item) => item.id != id)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          state.salesRepFilter,
        ),
      ),
    );
  }

  Future<String> downloadPdf(SalesOrder order) {
    return _repository.downloadOrderPdf(id: order.id, fileName: order.number);
  }

  Future<void> confirm(String id) async {
    await _repository.confirmOrder(id);
    await load();
  }

  Future<SalesOrder?> cancel(String id) async {
    final updated = await _repository.cancelOrder(id);
    if (updated != null) {
      _replaceOrInsert(updated);
      return updated;
    }
    return fetchDetail(id);
  }

  Future<SalesOrder> fetchDetail(String id, {bool updateList = true}) async {
    final detail = await _repository.getOrderById(id);
    if (updateList) _replaceOrInsert(detail);
    return detail;
  }

  void applyUpdated(SalesOrder updated) => _replaceOrInsert(updated);

  void _replaceOrInsert(SalesOrder updated) {
    final hasItem = state.items.any((item) => item.id == updated.id);
    final items = hasItem
        ? state.items
              .map((item) => item.id == updated.id ? updated : item)
              .toList(growable: false)
        : [updated, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          state.salesRepFilter,
        ),
      ),
    );
  }

  List<SalesOrder> _applyFilters(
    List<SalesOrder> source,
    String query,
    String? status,
    String? salesRep,
  ) {
    final q = query.trim().toLowerCase();
    return source
        .where((item) {
          final matchesStatus = status == null || item.status == status;
          final matchesRep = salesRep == null || item.salesRep == salesRep;
          final matchesQuery =
              q.isEmpty ||
              item.number.toLowerCase().contains(q) ||
              item.customerName.toLowerCase().contains(q) ||
              (item.quotationNumber?.toLowerCase().contains(q) ?? false) ||
              item.status.toLowerCase().contains(q);
          return matchesStatus && matchesRep && matchesQuery;
        })
        .toList(growable: false);
  }
}
