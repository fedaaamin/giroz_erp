import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';

mixin CrmLeadsOps on Cubit<CrmState> {
  GetLeads get crmGetLeads;
  AddLead get crmAddLead;
  UpdateLead get crmUpdateLead;

  int leadsRequestId = 0;
  List<Lead>? _lifetimeCacheLeadsRef;
  Map<String, double> _lifetimeTotalsByCustomer = const {};
  Map<String, int> _lifetimeCountsByCustomer = const {};

  Lead? findLead(String leadId) {
    for (final item in state.leads) {
      if (item.id == leadId) return item;
    }
    return null;
  }

  void setStageFilter(LeadStage? stage) {
    if (stage == null) {
      emit(state.copyWith(clearStageFilter: true));
      return;
    }
    emit(state.copyWith(stageFilter: stage));
  }

  void clearStageFilter() => emit(state.copyWith(clearStageFilter: true));

  void applyAdvancedFilters(LeadAdvancedFilters filters) {
    emit(state.copyWith(advancedFilters: filters));
  }

  void clearAdvancedFilters() =>
      emit(state.copyWith(clearAdvancedFilters: true));

  double calculateTotalAmountForStage(LeadStage stage) {
    var total = 0.0;
    for (final lead in state.visibleLeads) {
      if (lead.stage == stage) total += lead.value;
    }
    return total;
  }

  String customerKeyForLead(Lead lead) => LeadCustomerKey.key(lead);

  void _ensureLifetimeCustomerCache() {
    if (identical(_lifetimeCacheLeadsRef, state.leads)) return;
    final totals = <String, double>{};
    final counts = <String, int>{};
    for (final lead in state.leads) {
      final key = customerKeyForLead(lead);
      totals[key] = (totals[key] ?? 0) + lead.value;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    _lifetimeCacheLeadsRef = state.leads;
    _lifetimeTotalsByCustomer = totals;
    _lifetimeCountsByCustomer = counts;
  }

  double calculateLifetimeTotalForCustomer(String customerId) {
    final key = customerId.trim().toLowerCase();
    if (key.isEmpty) return 0;
    _ensureLifetimeCustomerCache();
    return _lifetimeTotalsByCustomer[key] ?? 0;
  }

  int calculateLifetimeLeadCountForCustomer(String customerId) {
    final key = customerId.trim().toLowerCase();
    if (key.isEmpty) return 0;
    _ensureLifetimeCustomerCache();
    return _lifetimeCountsByCustomer[key] ?? 0;
  }

  Future<Lead> addLead(Lead lead) async {
    final requestId = ++leadsRequestId;

    if (!isClosed) {
      emit(
        state.copyWith(
          leads: [lead, ...state.leads.where((e) => e.id != lead.id)],
          leadsLoading: false,
          clearStageFilter: true,
          clearAdvancedFilters: true,
          clearError: true,
          lastMoveMessage: 'Lead created',
        ),
      );
    }

    final created = await crmAddLead(lead);
    if (isClosed || requestId != leadsRequestId) return created;

    final leads = List<Lead>.from(await crmGetLeads());
    if (isClosed || requestId != leadsRequestId) return created;

    emit(
      state.copyWith(
        leads: [
          created,
          ...leads.where((e) => e.id != created.id),
        ],
        leadsLoading: false,
        clearStageFilter: true,
        clearAdvancedFilters: true,
      ),
    );
    return created;
  }

  Future<Lead> saveLead(Lead lead) async {
    final updated = await crmUpdateLead(lead);
    final exists = state.leads.any((e) => e.id == updated.id);
    final leads = exists
        ? state.leads
            .map((e) => e.id == updated.id ? updated : e)
            .toList(growable: false)
        : [updated, ...state.leads];
    if (!isClosed) {
      emit(state.copyWith(leads: leads, leadsLoading: false, clearError: true));
    }
    return updated;
  }

  Future<Lead?> linkLeadQuotation({
    required String leadId,
    required String quotationNumber,
    required double value,
  }) async {
    final lead = findLead(leadId);
    if (lead == null) return null;

    final updated = await crmUpdateLead(
      lead.copyWith(
        quotationNumber: quotationNumber.trim(),
        value: value,
      ),
    );
    final leads = state.leads
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);
    if (!isClosed) {
      emit(
        state.copyWith(
          leads: leads,
          lastMoveMessage: 'Quotation linked to lead',
        ),
      );
    }
    return updated;
  }
}
