import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/domain/usecases/sales_usecases.dart';

class QuotationsCubit extends Cubit<ListViewState<Quotation>> {
  QuotationsCubit({
    required GetQuotations getQuotations,
    required AddQuotation addQuotation,
    required UpdateQuotation updateQuotation,
  })  : _getQuotations = getQuotations,
        _addQuotation = addQuotation,
        _updateQuotation = updateQuotation,
        super(const ListViewState<Quotation>());

  final GetQuotations _getQuotations;
  final AddQuotation _addQuotation;
  final UpdateQuotation _updateQuotation;

  static const statuses = ['Draft', 'Pending', 'Approved', 'Rejected'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getQuotations();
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
          errorMessage: 'Failed to load quotations',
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

  Future<void> add(Quotation quotation) async {
    final created = await _addQuotation(quotation);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(Quotation quotation) async {
    final updated = await _updateQuotation(quotation);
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

  List<Quotation> _applyFilters(
    List<Quotation> source,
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
