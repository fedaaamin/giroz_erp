import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/domain/usecases/sales_usecases.dart';

class DeliveriesCubit extends Cubit<ListViewState<Delivery>> {
  DeliveriesCubit({
    required GetDeliveries getDeliveries,
    required AddDelivery addDelivery,
    required UpdateDelivery updateDelivery,
  })  : _getDeliveries = getDeliveries,
        _addDelivery = addDelivery,
        _updateDelivery = updateDelivery,
        super(const ListViewState<Delivery>());

  final GetDeliveries _getDeliveries;
  final AddDelivery _addDelivery;
  final UpdateDelivery _updateDelivery;

  static const statuses = ['Pending', 'In Progress', 'Completed', 'Cancelled'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getDeliveries();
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
          errorMessage: 'Failed to load deliveries',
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

  Future<void> add(Delivery delivery) async {
    final created = await _addDelivery(delivery);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(Delivery delivery) async {
    final updated = await _updateDelivery(delivery);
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
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.number.toLowerCase().contains(q) ||
          item.orderNumber.toLowerCase().contains(q) ||
          item.customerName.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
