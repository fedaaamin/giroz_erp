import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/crm/domain/entities/opportunity.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';

class OpportunitiesCubit extends Cubit<ListViewState<Opportunity>> {
  OpportunitiesCubit({
    required GetOpportunities getOpportunities,
    required AddOpportunity addOpportunity,
    required UpdateOpportunity updateOpportunity,
  })  : _getOpportunities = getOpportunities,
        _addOpportunity = addOpportunity,
        _updateOpportunity = updateOpportunity,
        super(const ListViewState<Opportunity>());

  final GetOpportunities _getOpportunities;
  final AddOpportunity _addOpportunity;
  final UpdateOpportunity _updateOpportunity;

  static const statuses = ['Open', 'Won', 'Lost'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getOpportunities();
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
          errorMessage: 'Failed to load opportunities',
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

  Future<void> add(Opportunity opportunity) async {
    final created = await _addOpportunity(opportunity);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(Opportunity opportunity) async {
    final updated = await _updateOpportunity(opportunity);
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

  List<Opportunity> _applyFilters(
    List<Opportunity> source,
    String query,
    String? status,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.customerName.toLowerCase().contains(q) ||
          item.stage.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
