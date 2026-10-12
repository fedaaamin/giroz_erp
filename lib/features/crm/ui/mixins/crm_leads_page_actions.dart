import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_write_request.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/ui/screens/add_lead_page.dart';
import 'package:giroz_erp/features/crm/ui/screens/crm_leads_page.dart';
import 'package:giroz_erp/features/crm/ui/screens/lead_details_page.dart';
import 'package:giroz_erp/features/crm/ui/widgets/crm_quotation_flow.dart';
import 'package:giroz_erp/features/crm/ui/widgets/crm_sales_order_flow.dart';
import 'package:giroz_erp/features/crm/ui/widgets/deleted/lead_deletion_flow.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_move_dialogs.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import '../widgets/search/crm_advanced_search_sheet_show.dart';

mixin CrmLeadsPageActions on State<CrmLeadsPage> {
  ScrollController get leadsScrollController;

  Future<void> openAdvancedSearch() async {
    final cubit = context.read<CrmCubit>();
    await cubit.loadSearchLookups();
    if (!mounted) return;
    final result = await showCrmAdvancedSearchSheet(
      context: context,
      initial: cubit.state.advancedFilters,
    );
    if (result == null || !mounted) return;
    cubit.applyAdvancedFilters(result);
  }

  void openLeadDetails(LeadCard card) {
    final claims = context.read<ClaimsCubit>().state;
    if (!CrmClaimAccess.canOpenLeadDetails(claims)) return;
    final cubit = context.read<CrmCubit>();
    final fresh = cubit.state.leads.where((e) => e.id == card.id);
    final currentCard = fresh.isEmpty ? card : fresh.first;
    final canDelete = CrmClaimAccess.canDeleteLead(claims);
    Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => LeadDetailsPage(
          card: currentCard,
          onHome: widget.onHome,
          onUpdate: cubit.saveLead,
          onDelete: canDelete
              ? (leadId) => _deleteById(leadId)
              : null,
          onLoadDetails: cubit.loadLeadDetails,
          onAddComment: (historyLineId, comment) =>
              cubit.addMoveCommentToHistory(
                historyLineId: historyLineId,
                comment: comment,
              ),
          onEditComment: (commentId, commentText) => cubit.updateLeadComment(
            commentId: commentId,
            commentText: commentText,
          ),
          onDeleteComment: cubit.deleteLeadComment,
          customers: cubit.state.lookups.customers,
          salesPeople: cubit.state.lookups.salesUsers,
          campaigns: cubit.state.campaigns,
          outsideChannels: cubit.state.outsideChannels,
          stages: cubit.state.lookups.stages,
        ),
      ),
    );
  }

  Future<void> openEditLead(LeadCard card) async {
    final cubit = context.read<CrmCubit>();
    final claims = context.read<ClaimsCubit>().state;
    final stage =
        cubit.state.stageById[card.statusId]?.stage ?? LeadStage.lead;
    if (!cubit.canEditOrDelete(card)) return;
    if (!CrmClaimAccess.canEditLeadCard(claims, card, stage: stage)) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    await cubit.loadCampaignLookups();
    if (!mounted) return;

    final LeadWriteRequest seeded;
    try {
      seeded = await cubit.loadLeadForEdit(card);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      return;
    }
    if (!mounted) return;

    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          initialRequest: seeded,
          onHome: widget.onHome,
          salesPeople: cubit.state.lookups.salesUsers,
          customers: cubit.state.lookups.customers,
          campaigns: cubit.state.campaigns,
          outsideChannels: cubit.state.outsideChannels,
          leadSources: cubit.state.lookups.leadSourceLookUp,
          onCreated: (updated) async {
            await cubit.saveLead(updated);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.crmLeadUpdated)));
          },
        ),
      ),
    );
  }

  Future<bool> deleteLeadCard(LeadCard card) => _deleteById(card.id);

  Future<bool> _deleteById(String leadId) async {
    final cubit = context.read<CrmCubit>();
    final claims = context.read<ClaimsCubit>().state;
    if (!CrmClaimAccess.canDeleteLead(claims)) return false;
    final card = cubit.findLead(leadId);
    if (card == null || !cubit.canEditOrDelete(card) || !mounted) return false;
    await cubit.loadDeleteReasons();
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    final reason = await showLeadDeletionReasonFlow(
      context: context,
      cubit: cubit,
    );
    if (reason == null || !mounted) return false;
    final ok = await cubit.deleteLead(leadId: leadId, deletionReason: reason);
    if (!ok || !mounted) return false;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmLeadDeleted)));
    return true;
  }

  Future<void> openAddLead() async {
    final cubit = context.read<CrmCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    await cubit.loadCampaignLookups();
    if (!mounted) return;

    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AddLeadPage(
          onHome: widget.onHome,
          salesPeople: cubit.state.lookups.salesUsers,
          customers: cubit.state.lookups.customers,
          campaigns: cubit.state.campaigns,
          outsideChannels: cubit.state.outsideChannels,
          leadSources: cubit.state.lookups.leadSourceLookUp,
          onCreated: (lead) async {
            await cubit.addLead(lead);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.crmLeadCreated)));
          },
        ),
      ),
    );

    if (!mounted) return;
    if (leadsScrollController.hasClients) {
      leadsScrollController.jumpTo(0);
    }
  }

  Future<void> handleStageDrop(
    LeadCard card,
    CrmPipelineStageLookUp column,
  ) async {
    final cubit = context.read<CrmCubit>();
    final claims = context.read<ClaimsCubit>().state;
    final l10n = AppLocalizations.of(context);
    final target = column.stage;
    final fromStage =
        cubit.state.stageById[card.statusId]?.stage ?? LeadStage.lead;
    if (!CrmClaimAccess.canMoveLeadCard(claims, fromStage, column)) {
      cubit.endDrag();
      return;
    }
    final gates = cubit.gatesForMove(card, column);
    final payload = await runStageMoveGates(
      context: context,
      card: card,
      fromStage: fromStage,
      target: target,
      gates: gates,
    );
    if (payload == null || !mounted) {
      cubit.endDrag();
      return;
    }

    // Quotation stage: create quotation first, then move status (avoids QTN=0).
    if (payload.openQuotationForm && column.isQuotation) {
      if (!CrmClaimAccess.canCreateQuotation(claims)) {
        cubit.endDrag();
        return;
      }
      final quotation = await createCrmQuotationForLead(
        context: context,
        card: card,
      );
      if (!mounted || quotation == null) {
        cubit.endDrag();
        return;
      }
      final movePayload = payload.copyWith(
        quotationNumber: quotation.number.trim().isNotEmpty
            ? quotation.number
            : payload.quotationNumber,
        estimatedValue: quotation.amount > 0
            ? quotation.amount
            : payload.estimatedValue,
      );
      final ok = await cubit.moveLeadToStage(
        leadId: card.id,
        target: target,
        payload: movePayload,
        statusId: column.id,
      );
      if (!mounted) {
        cubit.endDrag();
        return;
      }
      if (!ok) {
        cubit.endDrag();
        return;
      }
      cubit.setStageFilter(column.id);
      cubit.endDrag();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.quotationCreated)));
      return;
    }

    final ok = await cubit.moveLeadToStage(
      leadId: card.id,
      target: target,
      payload: payload,
      statusId: column.id,
    );
    if (!mounted) return;
    if (!ok) return;

    if (column.isSalesOrder) {
      if (!CrmClaimAccess.canCreateSalesOrder(claims)) return;
      final moved = _findCard(cubit, card.id);
      if (moved == null) return;
      try {
        final order = await createSalesOrderFromClosedWonLead(moved);
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.crmClosedWonSalesOrderCreated(order.number)),
            ),
          );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      }
      return;
    }

    final msg = target == LeadStage.negotiate
        ? l10n.crmMovedToNegotiate
        : cubit.state.lastMoveMessage;
    if (msg != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  LeadCard? _findCard(CrmCubit cubit, String id) {
    for (final item in cubit.state.leads) {
      if (item.id == id) return item;
    }
    return null;
  }
}
