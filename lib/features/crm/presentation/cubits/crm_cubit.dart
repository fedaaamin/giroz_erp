import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/domain/entities/deleted_lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_deletion_reason.dart';
import 'package:giroz_erp/features/crm/domain/entities/customer.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';

class CrmCubit extends Cubit<CrmState> {
  CrmCubit({
    required GetCrmAnalytics getCrmAnalytics,
    required GetLeads getLeads,
    required AddLead addLeadUseCase,
    required UpdateLead updateLead,
    required GetCustomers getCustomers,
    required AddCustomer addCustomer,
    required UpdateCustomer updateCustomer,
  })  : _getCrmAnalytics = getCrmAnalytics,
        _getLeads = getLeads,
        _addLeadUseCase = addLeadUseCase,
        _updateLead = updateLead,
        _getCustomers = getCustomers,
        _addCustomer = addCustomer,
        _updateCustomer = updateCustomer,
        super(const CrmState());

  final GetCrmAnalytics _getCrmAnalytics;
  final GetLeads _getLeads;
  final AddLead _addLeadUseCase;
  final UpdateLead _updateLead;
  final GetCustomers _getCustomers;
  final AddCustomer _addCustomer;
  final UpdateCustomer _updateCustomer;

  int _leadsRequestId = 0;
  bool _deletedLeadsSeeded = false;
  List<Lead>? _lifetimeCacheLeadsRef;
  Map<String, double> _lifetimeTotalsByCustomer = const {};
  Map<String, int> _lifetimeCountsByCustomer = const {};

  Future<void> load() async {
    emit(state.copyWith(status: CrmStatus.loading, clearError: true));
    try {
      final analytics = await _getCrmAnalytics();
      emit(
        state.copyWith(
          status: CrmStatus.success,
          analytics: analytics,
        ),
      );
      ensureDeletedLeadsSeeded();
    } catch (_) {
      emit(
        state.copyWith(
          status: CrmStatus.failure,
          errorMessage: 'Failed to load CRM analytics',
        ),
      );
    }
  }

  Future<void> loadLeads() async {
    if (isClosed) return;
    final requestId = ++_leadsRequestId;
    emit(state.copyWith(leadsLoading: true, clearError: true));
    try {
      final leads = await _getLeads();
      if (isClosed || requestId != _leadsRequestId) return;
      emit(
        state.copyWith(
          leads: List<Lead>.from(leads),
          leadsLoading: false,
        ),
      );
      ensureDeletedLeadsSeeded();
    } catch (_) {
      if (isClosed || requestId != _leadsRequestId) return;
      emit(
        state.copyWith(
          leadsLoading: false,
          errorMessage: 'Failed to load leads',
        ),
      );
    }
  }

  void ensureDeletedLeadsSeeded() {
    if (_deletedLeadsSeeded || state.deletedLeads.isNotEmpty) {
      _deletedLeadsSeeded = true;
      return;
    }
    _deletedLeadsSeeded = true;
    final now = DateTime.now();
    emit(
      state.copyWith(
        deletedLeads: [
          DeletedLead(
            id: 'dl1',
            name: 'Nour Hassan',
            company: 'Giroz Website',
            code: 'QTN-2024-045',
            deletionReason: 'High Price',
            deletedAt: now.subtract(const Duration(hours: 5)),
            assignedTo: 'Sarah Jenkins',
            value: 18500,
            email: 'nour@giroz.dev',
            phone: '+20 100 111 2233',
            source: 'Website',
          ),
          DeletedLead(
            id: 'dl2',
            name: 'Omar Khaled',
            company: 'Zenith Corp',
            code: 'QTN-2024-061',
            deletionReason: 'Competitor',
            deletedAt: now.subtract(const Duration(days: 1, hours: 3)),
            assignedTo: 'Ahmed Hassan',
            value: 42000,
            email: 'omar@zenith.io',
            phone: '+20 111 444 7788',
            source: 'Referral',
          ),
          DeletedLead(
            id: 'dl3',
            name: 'Layla Mansour',
            company: 'Horizon Retail',
            code: 'LD-2024-118',
            deletionReason: 'No Response',
            deletedAt: now.subtract(const Duration(days: 3)),
            assignedTo: 'Omar Farouk',
            value: 9600,
            email: 'layla@horizon.eg',
            source: 'Cold Call',
          ),
          DeletedLead(
            id: 'dl4',
            name: 'Karim Nabil',
            company: 'Al Noor Trading',
            code: 'QTN-2023-992',
            deletionReason: 'Budget Constraints',
            deletedAt: now.subtract(const Duration(days: 6, hours: 8)),
            assignedTo: 'Admin',
            value: 27500,
            email: 'karim@alnoor.com',
            source: 'Expo',
          ),
        ],
      ),
    );
  }

  void setBottomNavIndex(int index) {
    if (index == state.bottomNavIndex) return;
    emit(state.copyWith(bottomNavIndex: index));
    if (index == 1 && state.leads.isEmpty && !state.leadsLoading) {
      loadLeads();
    }
    if (index == 2) {
      ensureDeletedLeadsSeeded();
    }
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

  double calculateTotalAmountForStage(LeadStage stage) {
    var total = 0.0;
    for (final lead in state.visibleLeads) {
      if (lead.stage == stage) {
        total += lead.value;
      }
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

  void clearAdvancedFilters() =>
      emit(state.copyWith(clearAdvancedFilters: true));

  List<String> get deletionReasons {
    final defaults =
        LeadDeletionReason.defaults.map((e) => e.defaultLabel()).toList();
    final seen = <String>{};
    final merged = <String>[];
    for (final reason in [...defaults, ...state.customDeletionReasons]) {
      final key = reason.trim().toLowerCase();
      if (key.isEmpty || seen.contains(key)) continue;
      seen.add(key);
      merged.add(reason.trim());
    }
    return merged;
  }

  void addCustomDeletionReason(String reason) {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) return;
    final exists = deletionReasons.any(
      (e) => e.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) return;
    emit(
      state.copyWith(
        customDeletionReasons: [...state.customDeletionReasons, trimmed],
      ),
    );
  }

  bool deleteLead({
    required String leadId,
    required String deletionReason,
  }) {
    Lead? lead;
    for (final item in state.leads) {
      if (item.id == leadId) {
        lead = item;
        break;
      }
    }
    if (lead == null || !lead.stage.canEditOrDelete) return false;

    final reason = deletionReason.trim();
    if (reason.isEmpty) return false;

    final code = lead.quotationNumber?.trim();
    final deleted = DeletedLead(
      id: 'dl-${DateTime.now().millisecondsSinceEpoch}',
      name: lead.name,
      company: lead.company,
      code: code != null && code.isNotEmpty
          ? code
          : '#LD-${lead.id.replaceAll(RegExp(r'[^0-9]'), '').padLeft(5, '0')}',
      deletionReason: reason,
      deletedAt: DateTime.now(),
      assignedTo: lead.owner,
      value: lead.value,
      email: lead.email,
      phone: lead.phone,
      source: lead.source,
    );

    emit(
      state.copyWith(
        leads: state.leads
            .where((e) => e.id != leadId)
            .toList(growable: false),
        deletedLeads: [deleted, ...state.deletedLeads],
        lastMoveMessage: 'Lead deleted',
      ),
    );
    return true;
  }

  Future<Lead> addLead(Lead lead) async {
    final requestId = ++_leadsRequestId;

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

    final created = await _addLeadUseCase(lead);
    if (isClosed || requestId != _leadsRequestId) return created;

    final leads = List<Lead>.from(await _getLeads());
    if (isClosed || requestId != _leadsRequestId) return created;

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
    final updated = await _updateLead(lead);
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

  Future<bool> restoreDeletedLead(String deletedLeadId) async {
    DeletedLead? deleted;
    for (final item in state.deletedLeads) {
      if (item.id == deletedLeadId) {
        deleted = item;
        break;
      }
    }
    if (deleted == null) return false;

    final restored = Lead(
      id: 'lead-restored-${DateTime.now().millisecondsSinceEpoch}',
      name: deleted.name,
      company: deleted.company,
      source: deleted.source,
      stage: LeadStage.lead,
      email: deleted.email.isEmpty ? 'restored@lead.local' : deleted.email,
      phone: deleted.phone,
      createdAt: DateTime.now(),
      owner: deleted.assignedTo,
      quotationNumber: deleted.code,
      value: deleted.value,
    );

    emit(
      state.copyWith(
        deletedLeads: state.deletedLeads
            .where((e) => e.id != deletedLeadId)
            .toList(growable: false),
        lastMoveMessage: 'Lead restored',
      ),
    );
    await addLead(restored);
    return true;
  }

  bool permanentlyDeleteLead(String deletedLeadId) {
    final exists = state.deletedLeads.any((e) => e.id == deletedLeadId);
    if (!exists) return false;
    emit(
      state.copyWith(
        deletedLeads: state.deletedLeads
            .where((e) => e.id != deletedLeadId)
            .toList(growable: false),
        lastMoveMessage: 'Lead permanently deleted',
      ),
    );
    return true;
  }

  void startDrag(Lead lead) {
    emit(
      state.copyWith(
        draggingLeadId: lead.id,
        dragFromStage: lead.stage,
        clearMoveMessage: true,
      ),
    );
  }

  void endDrag() => emit(state.copyWith(clearDrag: true));

  List<StageMoveGate> gatesForMove(Lead lead, LeadStage target) {
    return StageTransitionPolicy.gatesFor(from: lead.stage, to: target);
  }

  bool canDropOn(LeadStage target) => state.canDropOn(target);

  Future<Lead?> linkLeadQuotation({
    required String leadId,
    required String quotationNumber,
    required double value,
  }) async {
    Lead? lead;
    for (final item in state.leads) {
      if (item.id == leadId) {
        lead = item;
        break;
      }
    }
    if (lead == null) return null;

    final updated = await _updateLead(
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

  Future<bool> moveLeadToStage({
    required String leadId,
    required LeadStage target,
    StageMovePayload payload = const StageMovePayload(),
    String? movedBy,
  }) async {
    Lead? lead;
    for (final item in state.leads) {
      if (item.id == leadId) {
        lead = item;
        break;
      }
    }
    if (lead == null) return false;

    final fromStage = lead.stage;
    final gates = StageTransitionPolicy.gatesFor(
      from: fromStage,
      to: target,
    );
    if (gates.contains(StageMoveGate.blocked)) return false;

    if (gates.contains(StageMoveGate.quotationDetails)) {
      final qtn = payload.quotationNumber?.trim() ?? '';
      if (qtn.isEmpty || (payload.estimatedValue ?? 0) <= 0) {
        return false;
      }
    }
    if (gates.contains(StageMoveGate.negotiateConfirm) &&
        !payload.negotiateConfirmed) {
      return false;
    }
    if (gates.contains(StageMoveGate.closedWonSalesOrderConfirm) &&
        !payload.closedWonSalesOrderConfirmed) {
      return false;
    }
    if (gates.contains(StageMoveGate.quotationFreeze) &&
        !payload.freezeConfirmed) {
      return false;
    }
    if (gates.contains(StageMoveGate.skipWarning) && !payload.skipConfirmed) {
      return false;
    }
    if (gates.contains(StageMoveGate.closedWonDetails)) {
      if ((payload.finalDealValue ?? 0) <= 0 || payload.closeDate == null) {
        return false;
      }
    }
    if (gates.contains(StageMoveGate.closedLostReason)) {
      if (payload.lossReason == null) return false;
    }

    final actor = (movedBy ?? lead.owner).trim().isEmpty
        ? 'Admin'
        : (movedBy ?? lead.owner).trim();
    final historyEntry = LeadStageHistoryEntry(
      id: 'sh-${DateTime.now().microsecondsSinceEpoch}',
      from: fromStage,
      to: target,
      movedBy: actor,
      movedAt: DateTime.now(),
    );

    var next = lead.copyWith(
      stage: target,
      stageHistory: <LeadStageHistoryEntry>[
        historyEntry,
        ...lead.stageHistory,
      ],
    );

    if (gates.contains(StageMoveGate.quotationDetails)) {
      next = next.copyWith(
        quotationNumber: payload.quotationNumber!.trim(),
        value: payload.estimatedValue,
      );
    }
    if (gates.contains(StageMoveGate.negotiateConfirm) ||
        gates.contains(StageMoveGate.quotationFreeze)) {
      next = next.copyWith(quotationFrozen: true);
    }
    if (gates.contains(StageMoveGate.closedWonDetails)) {
      next = next.copyWith(
        value: payload.finalDealValue,
        closeDate: payload.closeDate,
        feedbackNotes: payload.feedbackNotes,
        clearLossReason: true,
      );
    }
    if (gates.contains(StageMoveGate.closedLostReason)) {
      next = next.copyWith(
        lossReason: payload.lossReason,
        closeDate: payload.closeDate ?? DateTime.now(),
        feedbackNotes: payload.feedbackNotes,
      );
    }

    final updated = await _updateLead(next);
    final mergedById = <String, Lead>{updated.id: updated};

    if (target.isClosed) {
      final siblings = await _mergeSiblingLeadsOnClose(
        closedLead: updated,
        target: target,
        payload: payload,
        actor: actor,
      );
      mergedById.addAll(siblings);
      await _upsertCustomerForClosedLeads(
        mergedById.values.toList(growable: false),
        target: target,
        canonicalCompany: LeadCustomerKey.canonicalCompany(updated),
      );
    }

    final leads = state.leads
        .map((e) => mergedById[e.id] ?? e)
        .toList(growable: false);

    emit(
      state.copyWith(
        leads: leads,
        clearDrag: true,
        lastMoveMessage: target.isClosed
            ? 'Customer leads merged and closed'
            : 'Lead moved to ${target.badgeLabel}',
      ),
    );
    return true;
  }

  Future<Map<String, Lead>> _mergeSiblingLeadsOnClose({
    required Lead closedLead,
    required LeadStage target,
    required StageMovePayload payload,
    required String actor,
  }) async {
    final customerKey = LeadCustomerKey.key(closedLead);
    final canonicalCompany = LeadCustomerKey.canonicalCompany(closedLead);
    final closeDate = payload.closeDate ?? DateTime.now();
    final merged = <String, Lead>{};

    for (final sibling in state.leads) {
      if (sibling.id == closedLead.id) continue;
      if (LeadCustomerKey.key(sibling) != customerKey) continue;

      var next = sibling;
      final needsCompany =
          LeadCustomerKey.canonicalCompany(sibling) != canonicalCompany;

      if (!sibling.stage.isClosed) {
        final historyEntry = LeadStageHistoryEntry(
          id: 'sh-${DateTime.now().microsecondsSinceEpoch}-${sibling.id}',
          from: sibling.stage,
          to: target,
          movedBy: actor,
          movedAt: DateTime.now(),
        );
        next = sibling.copyWith(
          company: canonicalCompany,
          stage: target,
          stageHistory: <LeadStageHistoryEntry>[
            historyEntry,
            ...sibling.stageHistory,
          ],
          quotationFrozen: sibling.quotationFrozen ||
              sibling.stage.order >= LeadStage.quotation.order,
        );
        if (target == LeadStage.closedWon) {
          next = next.copyWith(
            closeDate: closeDate,
            feedbackNotes: payload.feedbackNotes,
            clearLossReason: true,
          );
        } else {
          next = next.copyWith(
            lossReason: payload.lossReason,
            closeDate: closeDate,
            feedbackNotes: payload.feedbackNotes,
          );
        }
      } else if (needsCompany) {
        next = sibling.copyWith(company: canonicalCompany);
      } else {
        continue;
      }

      final persisted = await _updateLead(next);
      merged[persisted.id] = persisted;
    }

    return merged;
  }

  Future<void> _upsertCustomerForClosedLeads(
    List<Lead> customerLeads, {
    required LeadStage target,
    required String canonicalCompany,
  }) async {
    if (canonicalCompany.isEmpty || customerLeads.isEmpty) return;

    final lifetimeValue = customerLeads
        .where((e) => e.stage == LeadStage.closedWon)
        .fold<double>(0, (sum, e) => sum + e.value);
    final primary = customerLeads.first;
    final customers = await _getCustomers();
    final lookup = canonicalCompany.toLowerCase();

    Customer? existing;
    for (final customer in customers) {
      if (customer.name.trim().toLowerCase() == lookup) {
        existing = customer;
        break;
      }
    }

    if (existing != null) {
      await _updateCustomer(
        existing.copyWith(
          lifetimeValue: lifetimeValue,
          status: target == LeadStage.closedWon ? 'Active' : existing.status,
        ),
      );
      return;
    }

    await _addCustomer(
      Customer(
        id: 'c-${DateTime.now().millisecondsSinceEpoch}',
        name: canonicalCompany,
        industry: '',
        email: primary.email,
        phone: primary.phone,
        status: target == LeadStage.closedWon ? 'Active' : 'Inactive',
        lifetimeValue: lifetimeValue,
      ),
    );
  }
}
