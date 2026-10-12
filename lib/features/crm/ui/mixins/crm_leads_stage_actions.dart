import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/ui/screens/crm_leads_page.dart';
import 'package:giroz_erp/features/crm/ui/widgets/crm_quotation_flow.dart';
import 'package:giroz_erp/features/crm/ui/widgets/crm_sales_order_flow.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_move_dialogs.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Board drag-and-drop stage transitions (gates + QTN/SO side effects).
mixin CrmLeadsStageActions on State<CrmLeadsPage> {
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
