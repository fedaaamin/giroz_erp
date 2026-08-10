import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/domain/usecases/sales_usecases.dart';

class OrdersCubit extends Cubit<ListViewState<SalesOrder>> {
  OrdersCubit({
    required GetOrders getOrders,
    required AddOrder addOrder,
    required UpdateOrder updateOrder,
  })  : _getOrders = getOrders,
        _addOrder = addOrder,
        _updateOrder = updateOrder,
        super(const ListViewState<SalesOrder>());

  final GetOrders _getOrders;
  final AddOrder _addOrder;
  final UpdateOrder _updateOrder;

  static const statuses = ['Open', 'In Progress', 'Completed', 'Cancelled'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getOrders();
      emit(
        state.copyWith(
          status: ListStatus.success,
          items: items,
          visibleItems: _applyFilters(items, state.query, state.statusFilter),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load orders',
        ),
      );
    }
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

  Future<void> add(SalesOrder order) async {
    final created = await _addOrder(order);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(SalesOrder order) async {
    final updated = await _updateOrder(order);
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

  List<SalesOrder> _applyFilters(
    List<SalesOrder> source,
    String query,
    String? status,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.number.toLowerCase().contains(q) ||
          item.customerName.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
