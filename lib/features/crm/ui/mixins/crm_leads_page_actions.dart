import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/ui/screens/add_lead_page.dart';
import 'package:giroz_erp/features/crm/ui/screens/crm_leads_page.dart';
import 'package:giroz_erp/features/crm/ui/screens/lead_details_page.dart';
import 'package:giroz_erp/features/crm/ui/widgets/crm_advanced_search_sheet.dart';
import 'package:giroz_erp/features/crm/ui/widgets/crm_quotation_flow.dart';
import 'package:giroz_erp/features/crm/ui/widgets/crm_sales_order_flow.dart';
import 'package:giroz_erp/features/crm/ui/widgets/deleted/lead_deletion_flow.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_move_dialogs.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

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

  void openLeadDetails(Lead lead) {
    final cubit = context.read<CrmCubit>();
    final fresh = cubit.state.leads.where((e) => e.id == lead.id);
    final current = fresh.isEmpty ? lead : fresh.first;
    Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => LeadDetailsPage(
          lead: current,
          onHome: widget.onHome,
          onUpdate: cubit.saveLead,
          onDelete: deleteLead,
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
          allLeads: cubit.state.leads,
          customers: cubit.state.lookups.customers,
          salesPeople: cubit.state.lookups.salesUsers,
          campaigns: cubit.state.campaigns,
          stages: cubit.state.lookups.stages,
        ),
      ),
    );
  }

  Future<void> openEditLead(Lead lead) async {
    final cubit = context.read<CrmCubit>();
    if (!cubit.canEditOrDelete(lead)) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          initialLead: lead,
          onHome: widget.onHome,
          salesPeople: cubit.state.lookups.salesUsers,
          customers: cubit.state.lookups.customers,
          campaigns: cubit.state.campaigns,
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

  Future<bool> deleteLead(Lead lead) async {
    final cubit = context.read<CrmCubit>();
    if (!cubit.canEditOrDelete(lead) || !mounted) return false;
    await cubit.loadDeleteReasons();
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    final reason = await showLeadDeletionReasonFlow(
      context: context,
      cubit: cubit,
    );
    if (reason == null || !mounted) return false;
    final ok = await cubit.deleteLead(leadId: lead.id, deletionReason: reason);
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

    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AddLeadPage(
          onHome: widget.onHome,
          salesPeople: cubit.state.lookups.salesUsers,
          customers: cubit.state.lookups.customers,
          campaigns: cubit.state.campaigns,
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

  Future<void> handleStageDrop(Lead lead, CrmPipelineStage column) async {
    final cubit = context.read<CrmCubit>();
    final l10n = AppLocalizations.of(context);
    final target = column.stage;
    final gates = cubit.gatesForMove(lead, column);
    final payload = await runStageMoveGates(
      context: context,
      lead: lead,
      target: target,
      gates: gates,
    );
    if (payload == null || !mounted) {
      cubit.endDrag();
      return;
    }
    final ok = await cubit.moveLeadToStage(
      leadId: lead.id,
      target: target,
      payload: payload,
      statusId: column.id,
    );
    if (!mounted) return;
    if (!ok) return;

    if (payload.openQuotationForm && column.isQuotation) {
      final moved = _findLead(cubit, lead.id);
      if (moved != null) {
        await runCrmQuotationCreationFlow(
          context: context,
          crmCubit: cubit,
          lead: moved,
        );
      }
      return;
    }

    if (column.isSalesOrder) {
      final moved = _findLead(cubit, lead.id);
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

  Lead? _findLead(CrmCubit cubit, String id) {
    for (final item in cubit.state.leads) {
      if (item.id == id) return item;
    }
    return null;
  }
}
