import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<StageMovePayload?> showCrmCreateQuotationConfirmDialog(
  BuildContext context,
  LeadCard card,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmCreateQuotationTitle(card.title)),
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

  final estimated = card.targetAmount > 0 ? card.targetAmount : 1.0;
  final existing = card.quotationNumber.trim();
  final quotationNumber = existing.isNotEmpty
      ? existing
      : 'QTN-${DateTime.now().year}-${card.id.hashCode.abs() % 900 + 100}';

  return StageMovePayload(
    quotationNumber: quotationNumber,
    estimatedValue: estimated,
    openQuotationForm: true,
  );
}
