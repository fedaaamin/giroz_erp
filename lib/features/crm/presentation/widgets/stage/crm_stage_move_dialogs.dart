import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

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
      await _showBlockedSheet(context, lead.stage, target);
      return null;
    }
    if (gate == StageMoveGate.quotationDetails) {
      final result = await _showCreateQuotationConfirmDialog(context, lead);
      if (result == null) return null;
      payload = payload.copyWith(
        quotationNumber: result.quotationNumber,
        estimatedValue: result.estimatedValue,
        openQuotationForm: result.openQuotationForm,
      );
      continue;
    }
    if (gate == StageMoveGate.negotiateConfirm) {
      final ok = await _showMoveToNegotiateDialog(context, lead);
      if (ok != true) return null;
      payload = payload.copyWith(negotiateConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.closedWonSalesOrderConfirm) {
      final ok = await _showCreateSalesOrderConfirmDialog(context, lead);
      if (ok != true) return null;
      payload = payload.copyWith(closedWonSalesOrderConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.quotationFreeze) {
      final ok = await _showQuotationFreezeDialog(context);
      if (ok != true) return null;
      payload = payload.copyWith(freezeConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.skipWarning) {
      final ok = await _showSkipWarningDialog(context);
      if (ok != true) return null;
      payload = payload.copyWith(skipConfirmed: true);
      continue;
    }
    if (gate == StageMoveGate.closedWonDetails) {
      final result = await _showClosedWonDialog(context, lead);
      if (result == null) return null;
      payload = payload.copyWith(
        finalDealValue: result.finalDealValue,
        closeDate: result.closeDate,
        feedbackNotes: result.feedbackNotes,
      );
      continue;
    }
    if (gate == StageMoveGate.closedLostReason) {
      final result = await _showClosedLostSheet(context);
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

Future<void> _showBlockedSheet(
  BuildContext context,
  LeadStage from,
  LeadStage to,
) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 32,
              backgroundColor: scheme.errorContainer,
              child: Icon(Icons.warning_amber_rounded, color: scheme.error),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.crmMoveBlockedTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.crmMoveBlockedBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              '${from.badgeLabel} → ${to.badgeLabel}',
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.crmAcknowledge),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<StageMovePayload?> _showCreateQuotationConfirmDialog(
  BuildContext context,
  Lead lead,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmCreateQuotationTitle(lead.name)),
        content: Text(l10n.crmCreateQuotationBody),
        actionsOverflowAlignment: OverflowBarAlignment.end,
        actionsOverflowDirection: VerticalDirection.down,
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.crmCreateQuotation),
          ),
        ],
      );
    },
  );
  if (confirmed != true) return null;

  final estimated = lead.value > 0 ? lead.value : 1.0;
  final quotationNumber = lead.quotationNumber?.trim().isNotEmpty == true
      ? lead.quotationNumber!.trim()
      : 'QTN-${DateTime.now().year}-${lead.id.hashCode.abs() % 900 + 100}';

  return StageMovePayload(
    quotationNumber: quotationNumber,
    estimatedValue: estimated,
    openQuotationForm: true,
  );
}

Future<bool?> _showMoveToNegotiateDialog(BuildContext context, Lead lead) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmMoveToNegotiateTitle),
        content: Text(l10n.crmMoveToNegotiateBody(lead.name)),
        actionsOverflowAlignment: OverflowBarAlignment.end,
        actionsOverflowDirection: VerticalDirection.down,
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.crmConfirmProceed),
          ),
        ],
      );
    },
  );
}

Future<bool?> _showCreateSalesOrderConfirmDialog(
  BuildContext context,
  Lead lead,
) {
  final l10n = AppLocalizations.of(context);
  final customerName = lead.company.trim().isNotEmpty ? lead.company : lead.name;
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmCreateSalesOrderTitle),
        content: Text(l10n.crmCreateSalesOrderBody(customerName)),
        actionsOverflowAlignment: OverflowBarAlignment.end,
        actionsOverflowDirection: VerticalDirection.down,
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.crmCreateAndConfirm),
          ),
        ],
      );
    },
  );
}

Future<bool?> _showQuotationFreezeDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmQuotationFreezeTitle),
        content: Text(l10n.crmQuotationFreezeBody),
        actionsOverflowAlignment: OverflowBarAlignment.end,
        actionsOverflowDirection: VerticalDirection.down,
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.crmConfirmProceed),
          ),
        ],
      );
    },
  );
}

Future<bool?> _showSkipWarningDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmSkipStagesTitle),
        content: Text(l10n.crmSkipStagesBody),
        actionsOverflowAlignment: OverflowBarAlignment.end,
        actionsOverflowDirection: VerticalDirection.down,
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.crmConfirmProceed),
          ),
        ],
      );
    },
  );
}

Future<StageMovePayload?> _showClosedWonDialog(
  BuildContext context,
  Lead lead,
) async {
  final l10n = AppLocalizations.of(context);
  final valueCtrl = TextEditingController(
    text: lead.value > 0 ? lead.value.toStringAsFixed(0) : '',
  );
  final notesCtrl = TextEditingController();
  var closeDate = DateTime.now();

  final result = await showDialog<StageMovePayload>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setLocal) {
          return AlertDialog(
            title: Text(l10n.crmClosedWonTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: valueCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        InputDecoration(labelText: l10n.crmFinalDealValue),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.crmCloseDate),
                    subtitle: Text(DateFormat.yMMMd().format(closeDate)),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: closeDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setLocal(() => closeDate = picked);
                    },
                  ),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 3,
                    decoration:
                        InputDecoration(labelText: l10n.crmFeedbackNotes),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () {
                  final value = double.tryParse(valueCtrl.text.trim());
                  if (value == null || value <= 0) return;
                  Navigator.pop(
                    context,
                    StageMovePayload(
                      finalDealValue: value,
                      closeDate: closeDate,
                      feedbackNotes: notesCtrl.text.trim(),
                    ),
                  );
                },
                child: Text(l10n.crmMarkWon),
              ),
            ],
          );
        },
      );
    },
  );
  Future<void>.delayed(const Duration(milliseconds: 350), () {
    valueCtrl.dispose();
    notesCtrl.dispose();
  });
  return result;
}

Future<StageMovePayload?> _showClosedLostSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  LeadLossReason? selected;
  final notesCtrl = TextEditingController();

  return showModalBottomSheet<StageMovePayload>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return StatefulBuilder(
        builder: (context, setLocal) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.crmClosedLostTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.crmClosedLostBody,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: LeadLossReason.values.map((reason) {
                      final on = selected == reason;
                      return ChoiceChip(
                        label: Text(reason.label),
                        selected: on,
                        onSelected: (_) => setLocal(() => selected = reason),
                        selectedColor: AppColors.secondary.withValues(alpha: 0.15),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration:
                        InputDecoration(labelText: l10n.crmFeedbackNotes),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: selected == null
                          ? null
                          : () {
                              Navigator.pop(
                                context,
                                StageMovePayload(
                                  lossReason: selected,
                                  closeDate: DateTime.now(),
                                  feedbackNotes: notesCtrl.text.trim(),
                                ),
                              );
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                      ),
                      child: Text(l10n.crmMarkLost),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  ).whenComplete(notesCtrl.dispose);
}
