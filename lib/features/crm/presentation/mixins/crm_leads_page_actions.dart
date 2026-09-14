import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/pages/add_lead_page.dart';
import 'package:giroz_erp/features/crm/presentation/pages/crm_leads_page.dart';
import 'package:giroz_erp/features/crm/presentation/pages/lead_details_page.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/crm_advanced_search_sheet.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/crm_quotation_flow.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/crm_sales_order_flow.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/deleted/lead_deletion_flow.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_move_dialogs.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

mixin CrmLeadsPageActions on State<CrmLeadsPage> {
  ScrollController get leadsScrollController;

  Future<void> openAdvancedSearch() async {
    final cubit = context.read<CrmCubit>();
    final result = await showCrmAdvancedSearchSheet(
      context: context,
      initial: cubit.state.advancedFilters,
      leads: cubit.state.leads,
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
          allLeads: cubit.state.leads,
          salesPeople: cubit.state.leads
              .map((e) => e.owner)
              .where((e) => e.trim().isNotEmpty)
              .toSet()
              .toList(growable: false),
        ),
      ),
    );
  }

  Future<void> openEditLead(Lead lead) async {
    if (!lead.stage.canEditOrDelete) return;
    final cubit = context.read<CrmCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final salesPeople = cubit.state.leads
        .map((e) => e.owner)
        .where((e) => e.trim().isNotEmpty)
        .toSet()
        .toList(growable: false);
    final customers = cubit.state.leads
        .map((e) => e.company)
        .where((e) => e.trim().isNotEmpty)
        .toSet()
        .toList(growable: false);

    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          initialLead: lead,
          onHome: widget.onHome,
          salesPeople: salesPeople,
          customers: customers,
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
    if (!lead.stage.canEditOrDelete || !mounted) return false;
    final cubit = context.read<CrmCubit>();
    final l10n = AppLocalizations.of(context);
    final reason = await showLeadDeletionReasonFlow(
      context: context,
      cubit: cubit,
    );
    if (reason == null || !mounted) return false;
    final ok = cubit.deleteLead(leadId: lead.id, deletionReason: reason);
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
    final salesPeople = cubit.state.leads
        .map((e) => e.owner)
        .where((e) => e.trim().isNotEmpty)
        .toSet()
        .toList(growable: false);
    final customers = cubit.state.leads
        .map((e) => e.company)
        .where((e) => e.trim().isNotEmpty)
        .toSet()
        .toList(growable: false);

    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AddLeadPage(
          onHome: widget.onHome,
          salesPeople: salesPeople,
          customers: customers,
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

  Future<void> handleStageDrop(Lead lead, LeadStage target) async {
    final cubit = context.read<CrmCubit>();
    final l10n = AppLocalizations.of(context);
    final gates = cubit.gatesForMove(lead, target);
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
    );
    if (!mounted) return;
    if (!ok) return;

    if (payload.openQuotationForm && target == LeadStage.quotation) {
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

    if (target == LeadStage.closedWon) {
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
