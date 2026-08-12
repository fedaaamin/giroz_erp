import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/domain/usecases/sales_usecases.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/orders_state.dart';

class OrdersCubit extends Cubit<OrdersListState> {
  OrdersCubit({
    required GetOrders getOrders,
    required AddOrder addOrder,
    required UpdateOrder updateOrder,
  })  : _getOrders = getOrders,
        _addOrder = addOrder,
        _updateOrder = updateOrder,
        super(const OrdersListState());

  final GetOrders _getOrders;
  final AddOrder _addOrder;
  final UpdateOrder _updateOrder;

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
      final items = await _getOrders();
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
    final created = await _addOrder(order);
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
    final updated = await _updateOrder(order);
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
