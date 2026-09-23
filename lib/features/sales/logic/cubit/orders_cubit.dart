import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_state.dart';

class OrdersCubit extends Cubit<OrdersListState> {
  OrdersCubit({required SalesRepository repository})
      : _repository = repository,
        super(const OrdersListState());

  final SalesRepository _repository;

  static const statuses = [
    'Draft',
    'Pending',
    'Confirmed',
    'Processing',
  ];

  static const salesReps = [
    'John Smith',
    'Sarah Johnson',
    'Michael Chen',
  ];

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
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _repository.getOrders();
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

  void applyFilters({
    String? query,
    String? status,
    String? salesRep,
  }) {
    final nextQuery = query ?? state.query;
    emit(
      state.copyWith(
        query: nextQuery,
        statusFilter: status,
        clearStatusFilter: status == null,
        salesRepFilter: salesRep,
        clearSalesRepFilter: salesRep == null,
        visibleItems: _applyFilters(
          state.items,
          nextQuery,
          status,
          salesRep,
        ),
      ),
    );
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
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesRep = salesRep == null || item.salesRep == salesRep;
      final matchesQuery = q.isEmpty ||
          item.number.toLowerCase().contains(q) ||
          item.customerName.toLowerCase().contains(q) ||
          (item.quotationNumber?.toLowerCase().contains(q) ?? false) ||
          item.status.toLowerCase().contains(q);
      return matchesStatus && matchesRep && matchesQuery;
    }).toList(growable: false);
  }
}
