import 'package:giroz_erp/features/crm/data/datasources/deleted_leads_seed.dart';
import 'package:giroz_erp/features/crm/domain/entities/deleted_lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_deletion_reason.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_leads_ops.dart';

mixin CrmDeletedLeadsOps on CrmLeadsOps {
  bool deletedLeadsSeeded = false;

  void ensureDeletedLeadsSeeded() {
    if (deletedLeadsSeeded || state.deletedLeads.isNotEmpty) {
      deletedLeadsSeeded = true;
      return;
    }
    deletedLeadsSeeded = true;
    emit(state.copyWith(deletedLeads: deletedLeadsSeed()));
  }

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
    final lead = findLead(leadId);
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
        leads: state.leads.where((e) => e.id != leadId).toList(growable: false),
        deletedLeads: [deleted, ...state.deletedLeads],
        lastMoveMessage: 'Lead deleted',
      ),
    );
    return true;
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
}
