import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_blocked_sheet.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_closed_lost_sheet.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_closed_won_dialog.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_negotiate_dialog.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_quotation_confirm_dialog.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_quotation_freeze_dialog.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_sales_order_confirm_dialog.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_skip_warning_dialog.dart';

Future<StageMovePayload?> runStageMoveGates({
  required BuildContext context,
  required Lead lead,
  required LeadStage target,
  required List<StageMoveGate> gates,
}) async {
  var payload = const StageMovePayload();

  for (final gate in gates) {
    if (!context.mounted) return null;
    if (gate == StageMoveGate.blocked) {
      await showCrmStageBlockedSheet(context, lead.stage, target);
      return null;
    }
    if (gate == StageMoveGate.quotationDetails) {
      final result = await showCrmCreateQuotationConfirmDialog(context, lead);
      if (result == null) return null;
      payload = payload.copyWith(
        quotationNumber: result.quotationNumber,
        estimatedValue: result.estimatedValue,
        openQuotationForm: result.openQuotationForm,
      );
      continue;
    }
    if (gate == StageMoveGate.negotiateConfirm) {
      final ok = await showCrmMoveToNegotiateDialog(context, lead);
      if (ok != true) return null;
      payload = payload.copyWith(negotiateConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.closedWonSalesOrderConfirm) {
      final ok = await showCrmCreateSalesOrderConfirmDialog(context, lead);
      if (ok != true) return null;
      payload = payload.copyWith(closedWonSalesOrderConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.quotationFreeze) {
      final ok = await showCrmQuotationFreezeDialog(context);
      if (ok != true) return null;
      payload = payload.copyWith(freezeConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.skipWarning) {
      final ok = await showCrmSkipWarningDialog(context);
      if (ok != true) return null;
      payload = payload.copyWith(skipConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.closedWonDetails) {
      final result = await showCrmClosedWonDialog(context, lead);
      if (result == null) return null;
      payload = payload.copyWith(
        finalDealValue: result.finalDealValue,
        closeDate: result.closeDate,
        feedbackNotes: result.feedbackNotes,
      );
      continue;
    }
    if (gate == StageMoveGate.closedLostReason) {
      final result = await showCrmClosedLostSheet(context);
      if (result == null) return null;
      payload = payload.copyWith(
        closeDate: result.closeDate,
        feedbackNotes: result.feedbackNotes,
        lossReason: result.lossReason,
      );
    }
  }
  return payload;
}
