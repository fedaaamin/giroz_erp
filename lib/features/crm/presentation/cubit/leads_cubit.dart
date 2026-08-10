import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';

class LeadsCubit extends Cubit<ListViewState<Lead>> {
  LeadsCubit({
    required GetLeads getLeads,
    required AddLead addLead,
    required UpdateLead updateLead,
  })  : _getLeads = getLeads,
        _addLead = addLead,
        _updateLead = updateLead,
        super(const ListViewState<Lead>());

  final GetLeads _getLeads;
  final AddLead _addLead;
  final UpdateLead _updateLead;

  static final statuses =
      LeadStage.values.map((e) => e.badgeLabel).toList(growable: false);

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getLeads();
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
          errorMessage: 'Failed to load leads',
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

  Future<void> add(Lead lead) async {
    final created = await _addLead(lead);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(Lead lead) async {
    final updated = await _updateLead(lead);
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

  List<Lead> _applyFilters(List<Lead> source, String query, String? status) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.company.toLowerCase().contains(q) ||
          item.email.toLowerCase().contains(q) ||
          item.source.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
