import 'package:giroz_erp/features/crm/domain/entities/customer.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_leads_ops.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';

mixin CrmStageOps on CrmLeadsOps {
  GetCustomers get crmGetCustomers;
  AddCustomer get crmAddCustomer;
  UpdateCustomer get crmUpdateCustomer;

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

  Future<bool> moveLeadToStage({
    required String leadId,
    required LeadStage target,
    StageMovePayload payload = const StageMovePayload(),
    String? movedBy,
  }) async {
    final lead = findLead(leadId);
    if (lead == null) return false;

    final fromStage = lead.stage;
    final gates = StageTransitionPolicy.gatesFor(
      from: fromStage,
      to: target,
    );
    if (!_payloadAllowsMove(gates, payload)) return false;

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
    next = _applyMovePayload(next, gates, payload);

    final updated = await crmUpdateLead(next);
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

  bool _payloadAllowsMove(List<StageMoveGate> gates, StageMovePayload payload) {
    if (gates.contains(StageMoveGate.blocked)) return false;
    if (gates.contains(StageMoveGate.quotationDetails)) {
      final qtn = payload.quotationNumber?.trim() ?? '';
      if (qtn.isEmpty || (payload.estimatedValue ?? 0) <= 0) return false;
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
    return true;
  }

  Lead _applyMovePayload(
    Lead next,
    List<StageMoveGate> gates,
    StageMovePayload payload,
  ) {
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
    return next;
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

      final persisted = await crmUpdateLead(next);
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
    final customers = await crmGetCustomers();
    final lookup = canonicalCompany.toLowerCase();

    Customer? existing;
    for (final customer in customers) {
      if (customer.name.trim().toLowerCase() == lookup) {
        existing = customer;
        break;
      }
    }

    if (existing != null) {
      await crmUpdateCustomer(
        existing.copyWith(
          lifetimeValue: lifetimeValue,
          status: target == LeadStage.closedWon ? 'Active' : existing.status,
        ),
      );
      return;
    }

    await crmAddCustomer(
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
