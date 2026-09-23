import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/hr/data/models/payroll.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';

class PayrollCubit extends Cubit<ListViewState<PayrollRecord>> {
  PayrollCubit({required HrRepository repository})
      : _repository = repository,
        super(const ListViewState<PayrollRecord>());

  final HrRepository _repository;

  static const statuses = ['Pending', 'Paid', 'Cancelled'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _repository.getPayroll();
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
          errorMessage: 'Failed to load payroll',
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

  Future<void> add(PayrollRecord record) async {
    final created = await _repository.addPayroll(record);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(PayrollRecord record) async {
    final updated = await _repository.updatePayroll(record);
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

  List<PayrollRecord> _applyFilters(
    List<PayrollRecord> source,
    String query,
    String? status,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.employeeName.toLowerCase().contains(q) ||
          item.period.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
