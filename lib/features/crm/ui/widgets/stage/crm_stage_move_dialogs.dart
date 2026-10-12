import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_blocked_sheet.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_closed_lost_sheet.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_closed_won_dialog.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_negotiate_dialog.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_quotation_confirm_dialog.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_quotation_freeze_dialog.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_sales_order_confirm_dialog.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_skip_warning_dialog.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<StageMovePayload?> runStageMoveGates({
  required BuildContext context,
  required LeadCard card,
  required LeadStage fromStage,
  required LeadStage target,
  required List<StageMoveGate> gates,
}) async {
  var payload = const StageMovePayload();

  for (final gate in gates) {
    if (!context.mounted) return null;
    if (gate == StageMoveGate.blocked) {
      await showCrmStageBlockedSheet(context, fromStage, target);
      return null;
    }
    if (gate == StageMoveGate.quotationRequired) {
      final l10n = AppLocalizations.of(context);
      await showCrmStageBlockedSheet(
        context,
        fromStage,
        target,
        title: l10n.crmMustCreateQuotationTitle,
        body: l10n.crmMustCreateQuotationBody,
      );
      return null;
    }
    if (gate == StageMoveGate.quotationDetails) {
      final result = await showCrmCreateQuotationConfirmDialog(context, card);
      if (result == null) return null;
      payload = payload.copyWith(
        quotationNumber: result.quotationNumber,
        estimatedValue: result.estimatedValue,
        openQuotationForm: result.openQuotationForm,
      );
      continue;
    }
    if (gate == StageMoveGate.negotiateConfirm) {
      final ok = await showCrmMoveToNegotiateDialog(context, card);
      if (ok != true) return null;
      payload = payload.copyWith(negotiateConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.closedWonSalesOrderConfirm) {
      final ok = await showCrmCreateSalesOrderConfirmDialog(context, card);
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
      final result = await showCrmClosedWonDialog(context, card);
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
