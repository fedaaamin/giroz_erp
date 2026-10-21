import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/sales/data/models/delivery.dart';
import 'package:giroz_erp/features/sales/data/models/delivery_create_request.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';

class DeliveriesCubit extends Cubit<ListViewState<Delivery>> {
  DeliveriesCubit({required SalesRepository repository})
      : _repository = repository,
        super(const ListViewState<Delivery>());

  final SalesRepository _repository;

  String? customerFilter;

  static const statuses = ['Pending', 'In Progress', 'Completed', 'Cancelled'];
  static const customers = [
    'Global Logistics Inc.',
    'Starlight Retail Group',
    'Apex Manufacturing',
    'Horizon Tech Solutions',
    'Al Noor Trading',
  ];

  bool get filtersActive =>
      state.query.trim().isNotEmpty ||
      state.statusFilter != null ||
      customerFilter != null;

  List<String> get customerOptions {
    final fromItems = state.items.map((e) => e.customerName);
    return {...customers, ...fromItems}.toList()..sort();
  }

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
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _repository.getDeliveries();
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

  Future<void> add(Delivery delivery) async {
    final created = await _repository.addDelivery(delivery);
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

  void _replaceDelivery(Delivery updated) {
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

  Future<void> update(Delivery delivery) async {
    final updated = await _repository.updateDelivery(delivery);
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

  List<Delivery> _applyFilters(
    List<Delivery> source,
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
